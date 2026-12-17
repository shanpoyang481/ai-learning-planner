import json
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

BACKEND_DIR = Path(__file__).resolve().parents[1]
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

import app as app_module  # noqa: E402
from learning_plan.domain.curriculum import CURRICULUM, REJECT_MESSAGE, STARTER_STEPS  # noqa: E402
from learning_plan.services.llm import parse_plan_content  # noqa: E402
from learning_plan.services.prompt_builder import build_messages, build_user_prompt  # noqa: E402

client = TestClient(app_module.app)

VALID_STUDENT = {
    "name": "小明",
    "gender": "男",
    "age": 21,
    "education": "本科",
    "knowledge": "MySQL，C语言基础语法",
    "habits": "早上昏昏欲睡，中午吃完饭犯困，晚上精神百倍",
}


@pytest.fixture(autouse=True)
def clean_llm_env(monkeypatch):
    for key in ("LLM_API_KEY", "MOCK_LLM", "LLM_BASE_URL", "LLM_MODEL"):
        monkeypatch.delenv(key, raising=False)
    limiter = client.app.state.rate_limiter
    limiter.limit_per_min = 30
    limiter.reset()


def test_health():
    resp = client.get("/api/health")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"
    assert resp.json()["curriculumCount"] == 8
    assert resp.json()["llm"]["configured"] is False
    assert "api_key" not in resp.json()["llm"]


def test_health_never_exposes_api_key(monkeypatch):
    monkeypatch.setenv("LLM_API_KEY", "secret-key-123")
    resp = client.get("/api/health")
    assert resp.json()["llm"]["configured"] is True
    assert "secret-key-123" not in resp.text


def test_other_education_returns_starter_advice_without_llm(monkeypatch):
    # 即便打开演示模式，也不应该走到大模型分支
    monkeypatch.setenv("MOCK_LLM", "1")
    resp = client.post("/api/plan", json={**VALID_STUDENT, "education": "其他"})
    assert resp.status_code == 200
    body = resp.json()
    assert body["success"] is True
    assert body["resultType"] == "rejected"
    assert body["message"] == REJECT_MESSAGE
    assert body["plan"] is None
    assert body["starterSteps"] == STARTER_STEPS
    # 文案不贬低、不劝退
    assert "非开发类" not in body["message"]
    assert "学历" in body["message"]


def test_plan_response_has_no_store_header():
    resp = client.post("/api/plan", json={**VALID_STUDENT, "education": "其他"})
    assert resp.headers.get("cache-control") == "no-store"
    assert resp.headers.get("x-content-type-options") == "nosniff"


@pytest.mark.parametrize(
    "changes, expected",
    [
        ({"name": "   "}, "请填写姓名"),
        ({"gender": "未知"}, "请选择性别"),
        ({"age": 5}, "年龄需在 10-80 岁之间"),
        ({"knowledge": ""}, "知识基础"),
        ({"habits": " "}, "请填写学习习惯"),
        ({"education": "小学"}, "学历需为以下选项之一"),
    ],
)
def test_invalid_fields_return_friendly_error(changes, expected):
    resp = client.post("/api/plan", json={**VALID_STUDENT, **changes})
    assert resp.status_code == 400
    body = resp.json()
    assert body["success"] is False
    assert body["resultType"] == "error"
    assert expected in body["message"]


def test_missing_field_and_non_numeric_age():
    payload = dict(VALID_STUDENT)
    payload.pop("habits")
    resp = client.post("/api/plan", json=payload)
    assert resp.status_code == 400
    assert "学习习惯" in resp.json()["message"]

    resp = client.post("/api/plan", json={**VALID_STUDENT, "age": "二十"})
    assert resp.status_code == 400
    assert "年龄" in resp.json()["message"]


def test_valid_student_gets_mock_plan(monkeypatch):
    monkeypatch.setenv("MOCK_LLM", "1")
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 200
    body = resp.json()
    assert body["success"] is True
    assert body["resultType"] == "plan"
    plan = body["plan"]
    assert plan["title"]
    assert plan["summary"]
    assert len(plan["stages"]) == 8
    assert [s["name"] for s in plan["stages"]] == [c["name"] for c in CURRICULUM]
    assert len(plan["weeklyPlan"]) == 7
    assert len(plan["tips"]) >= 3
    assert plan["rawText"] == ""


def test_missing_api_key_returns_helpful_error():
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 502
    body = resp.json()
    assert body["success"] is False
    assert "LLM_API_KEY" in body["message"]


def test_prompt_concatenates_student_and_curriculum():
    user_prompt = build_user_prompt(VALID_STUDENT)
    for key in ("本科", "21", "MySQL", "C语言基础语法", "晚上精神百倍"):
        assert key in user_prompt
    # 真实姓名不发送给第三方大模型（数据最小化）
    assert "小明" not in user_prompt
    for course in CURRICULUM:
        assert course["name"] in user_prompt
    messages = build_messages(VALID_STUDENT)
    assert [m["role"] for m in messages] == ["system", "user"]
    assert messages[1]["content"] == user_prompt
    assert "不得因学历" in messages[0]["content"]


def test_parse_plan_handles_code_fence_and_fallback():
    fenced = '```json\n{"title":"T","summary":"S","tags":["a"],"stages":[{"name":"vibecoding项目开发","duration":"d","goal":"g","topics":["t"],"practice":"p"}],"weeklyPlan":[{"day":"周一","focus":"f","tasks":"k"}],"tips":["x"]}\n```'
    plan = parse_plan_content(fenced)
    assert plan["title"] == "T"
    assert plan["stages"][0]["name"] == "vibecoding项目开发"
    assert len(plan["stages"]) == 8
    assert plan["weeklyPlan"][0]["tasks"] == "k"

    fallback = parse_plan_content("这不是 JSON，只是一段计划文本")
    assert fallback["stages"] == []
    assert "这不是 JSON" in fallback["rawText"]


class _FakeLLMHandler(BaseHTTPRequestHandler):
    captured: dict = {}

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = json.loads(self.rfile.read(length).decode("utf-8"))
        _FakeLLMHandler.captured = {
            "path": self.path,
            "authorization": self.headers.get("Authorization"),
            "body": body,
        }
        plan = {
            "title": "真实链路测试计划",
            "summary": "由本地假大模型服务返回",
            "tags": ["测试"],
            "stages": [
                {"name": c["name"], "duration": f"第 {i + 1} 周", "goal": "目标", "topics": ["重点"], "practice": "产出"}
                for i, c in enumerate(CURRICULUM)
            ],
            "weeklyPlan": [
                {"day": day, "focus": "重点", "tasks": "任务"}
                for day in ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
            ],
            "tips": ["建议一", "建议二", "建议三"],
        }
        content = "```json\n" + json.dumps(plan, ensure_ascii=False) + "\n```"
        payload = json.dumps({"choices": [{"message": {"role": "assistant", "content": content}}]}).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, *args):
        pass


def test_real_llm_http_flow_with_fake_openai_server(monkeypatch):
    server = ThreadingHTTPServer(("127.0.0.1", 0), _FakeLLMHandler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        monkeypatch.setenv("MOCK_LLM", "0")
        monkeypatch.setenv("LLM_API_KEY", "test-key")
        monkeypatch.setenv("LLM_BASE_URL", f"http://127.0.0.1:{server.server_port}/v1")
        monkeypatch.setenv("LLM_MODEL", "test-model")
        monkeypatch.setenv("LLM_JSON_MODE", "true")

        resp = client.post("/api/plan", json=VALID_STUDENT)
        assert resp.status_code == 200
        body = resp.json()
        assert body["success"] is True
        assert body["resultType"] == "plan"
        assert body["plan"]["title"] == "真实链路测试计划"
        assert len(body["plan"]["stages"]) == 8

        captured = _FakeLLMHandler.captured
        assert captured["path"] == "/v1/chat/completions"
        assert captured["authorization"] == "Bearer test-key"
        sent = captured["body"]
        assert sent["model"] == "test-model"
        assert sent["response_format"] == {"type": "json_object"}
        assert [m["role"] for m in sent["messages"]] == ["system", "user"]
        user_content = sent["messages"][1]["content"]
        for key in ("本科", "21", "MySQL", "C语言基础语法", "晚上精神百倍"):
            assert key in user_content
        assert "小明" not in user_content
        for course in CURRICULUM:
            assert course["name"] in user_content
    finally:
        server.shutdown()
        server.server_close()


def test_parse_plan_reconciles_fixed_curriculum():
    content = json.dumps(
        {
            "title": "T",
            "summary": "S",
            "stages": [
                {"name": "第 3 阶段：RAG智能体开发", "duration": "第 4 周", "goal": "g", "topics": ["t"], "practice": "p"},
                {"name": "vibecoding项目开发", "duration": "第 1 周", "goal": "g1", "topics": ["t1"], "practice": "p1"},
            ],
        },
        ensure_ascii=False,
    )
    plan = parse_plan_content(content)
    assert [s["name"] for s in plan["stages"]] == [c["name"] for c in CURRICULUM]
    assert plan["stages"][0]["goal"] == "g1"
    assert plan["stages"][2]["duration"] == "第 4 周"
    assert plan["stages"][1]["duration"] == "按计划推进"


def test_weekly_plan_is_normalized_to_seven_ordered_days():
    content = json.dumps(
        {
            "title": "T",
            "summary": "S",
            "stages": [{"name": "vibecoding项目开发", "duration": "d", "goal": "g", "topics": ["t"], "practice": "p"}],
            "weeklyPlan": [
                {"day": "星期日", "focus": "休息", "tasks": "复盘"},
                {"day": "周三", "focus": "练习", "tasks": "写代码"},
                {"day": "周三", "focus": "重复", "tasks": "重复项"},
            ],
        },
        ensure_ascii=False,
    )
    plan = parse_plan_content(content)
    assert [item["day"] for item in plan["weeklyPlan"]] == ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
    assert plan["weeklyPlan"][2]["focus"] == "练习"
    assert plan["weeklyPlan"][6]["focus"] == "休息"
    assert plan["weeklyPlan"][0]["tasks"]


def test_overlong_model_output_is_clipped():
    long_text = "学" * 500
    content = json.dumps(
        {
            "title": long_text,
            "summary": long_text,
            "tags": ["标签" * 20, "标签" * 20],
            "stages": [
                {"name": "vibecoding项目开发", "duration": long_text, "goal": long_text, "topics": [long_text] * 10, "practice": long_text}
            ],
            "weeklyPlan": [{"day": "周一", "focus": long_text, "tasks": long_text}],
            "tips": [long_text] * 10,
        },
        ensure_ascii=False,
    )
    plan = parse_plan_content(content)
    assert len(plan["title"]) <= 40
    assert len(plan["summary"]) <= 320
    assert len(plan["stages"][0]["goal"]) <= 160
    assert len(plan["stages"][0]["topics"]) <= 6
    assert len(plan["weeklyPlan"][0]["tasks"]) <= 160
    assert len(plan["tips"]) <= 5
    assert len(plan["tags"]) <= 5


def test_rate_limit_returns_friendly_429(monkeypatch):
    monkeypatch.setenv("MOCK_LLM", "1")
    limiter = client.app.state.rate_limiter
    limiter.limit_per_min = 2
    limiter.reset()
    for _ in range(2):
        resp = client.post("/api/plan", json=VALID_STUDENT)
        assert resp.status_code == 200
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 429
    assert resp.json()["success"] is False
    assert "频繁" in resp.json()["message"]
