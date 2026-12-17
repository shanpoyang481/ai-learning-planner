from __future__ import annotations

import json
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import pytest

from learning_plan.domain.curriculum import CURRICULUM

VALID_STUDENT = {
    "name": "小明",
    "gender": "男",
    "age": 21,
    "education": "本科",
    "knowledge": "MySQL，C语言基础语法",
    "habits": "早上昏昏欲睡，中午吃完饭犯困，晚上精神百倍",
}


def _valid_plan_content() -> str:
    plan = {
        "title": "失败注入测试计划",
        "summary": "用于验证大模型失败路径",
        "tags": ["测试"],
        "stages": [
            {
                "name": course["name"],
                "duration": f"第 {index + 1} 周",
                "goal": "目标",
                "topics": ["重点"],
                "practice": "产出",
            }
            for index, course in enumerate(CURRICULUM)
        ],
        "weeklyPlan": [
            {"day": day, "focus": "重点", "tasks": "任务"}
            for day in ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        ],
        "tips": ["建议一", "建议二", "建议三"],
    }
    return "```json\n" + json.dumps(plan, ensure_ascii=False) + "\n```"


class _FakeLLMHandler(BaseHTTPRequestHandler):
    status_code = 200
    content = ""
    delay = 0.0
    fail_first = False
    reject_json_mode = False
    calls: list[dict] = []

    def _send(self, status: int, payload: dict) -> None:
        data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = json.loads(self.rfile.read(length).decode("utf-8"))
        handler = type(self)
        handler.calls.append(body)
        if handler.delay:
            time.sleep(handler.delay)
        if handler.reject_json_mode and "response_format" in body:
            self._send(400, {"error": {"message": "response_format unsupported"}})
            return
        if handler.fail_first and len(handler.calls) == 1:
            self._send(500, {"error": {"message": "temporary"}})
            return
        if handler.status_code != 200:
            self._send(handler.status_code, {"error": {"message": "fake error"}})
            return
        self._send(200, {"choices": [{"message": {"role": "assistant", "content": handler.content}}]})

    def log_message(self, *args):
        pass


@pytest.fixture
def fake_llm(monkeypatch):
    _FakeLLMHandler.status_code = 200
    _FakeLLMHandler.content = _valid_plan_content()
    _FakeLLMHandler.delay = 0.0
    _FakeLLMHandler.fail_first = False
    _FakeLLMHandler.reject_json_mode = False
    _FakeLLMHandler.calls = []
    server = ThreadingHTTPServer(("127.0.0.1", 0), _FakeLLMHandler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    monkeypatch.setenv("MOCK_LLM", "0")
    monkeypatch.setenv("LLM_API_KEY", "test-key")
    monkeypatch.setenv("LLM_BASE_URL", f"http://127.0.0.1:{server.server_port}/v1")
    monkeypatch.setenv("LLM_MODEL", "test-model")
    monkeypatch.setenv("LLM_JSON_MODE", "true")
    yield server
    server.shutdown()
    server.server_close()


def test_missing_api_key_returns_llm_not_configured(client, monkeypatch):
    monkeypatch.delenv("MOCK_LLM", raising=False)
    monkeypatch.delenv("LLM_API_KEY", raising=False)
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 502
    body = resp.json()
    assert body["code"] == "LLM_NOT_CONFIGURED"
    assert "LLM_API_KEY" in body["message"]


def test_llm_401_maps_to_upstream_error(client, fake_llm):
    _FakeLLMHandler.status_code = 401
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 502
    body = resp.json()
    assert body["code"] == "LLM_UPSTREAM"
    assert "鉴权" in body["message"]


def test_llm_429_retries_once_then_maps_to_upstream(client, fake_llm):
    _FakeLLMHandler.status_code = 429
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 502
    body = resp.json()
    assert body["code"] == "LLM_UPSTREAM"
    assert "频繁" in body["message"]
    assert len(_FakeLLMHandler.calls) == 2


def test_llm_timeout_maps_to_timeout_code(client, fake_llm, monkeypatch):
    _FakeLLMHandler.delay = 0.5
    monkeypatch.setenv("LLM_TIMEOUT", "0.1")
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 502
    body = resp.json()
    assert body["code"] == "LLM_TIMEOUT"
    assert "超时" in body["message"]


def test_llm_empty_content_maps_to_upstream(client, fake_llm):
    _FakeLLMHandler.content = ""
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 502
    body = resp.json()
    assert body["code"] == "LLM_UPSTREAM"
    assert "空内容" in body["message"]


def test_llm_retries_once_on_500_then_succeeds(client, fake_llm):
    _FakeLLMHandler.fail_first = True
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 200
    body = resp.json()
    assert body["success"] is True
    assert body["code"] == "OK"
    assert len(body["plan"]["stages"]) == 8
    assert len(_FakeLLMHandler.calls) == 2


def test_llm_json_mode_falls_back_on_400(client, fake_llm):
    _FakeLLMHandler.reject_json_mode = True
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 200
    assert resp.json()["success"] is True
    assert len(_FakeLLMHandler.calls) == 2
    assert "response_format" in _FakeLLMHandler.calls[0]
    assert "response_format" not in _FakeLLMHandler.calls[1]


def test_plan_success_and_rejected_carry_ok_code(client, monkeypatch):
    monkeypatch.setenv("MOCK_LLM", "1")
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 200
    assert resp.json()["code"] == "OK"

    resp = client.post("/api/plan", json={**VALID_STUDENT, "education": "其他"})
    assert resp.status_code == 200
    assert resp.json()["code"] == "OK"
    assert resp.json()["resultType"] == "rejected"


def test_unexpected_plan_error_returns_internal_code(client, monkeypatch):
    monkeypatch.setenv("MOCK_LLM", "1")

    async def _boom(student):
        raise RuntimeError("boom")

    monkeypatch.setattr("learning_plan.services.plan_service.generate_study_plan", _boom)
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 500
    body = resp.json()
    assert body["code"] == "INTERNAL"
    assert "服务器内部错误" in body["message"]
