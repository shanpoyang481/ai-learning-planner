from __future__ import annotations

import asyncio
import json
import logging
import time

from starlette.requests import Request

from learning_plan.errors import handle_unexpected_error
from learning_plan.logging_setup import JsonFormatter
from learning_plan.security.rate_limit import RateLimiter

VALID_STUDENT = {
    "name": "小明",
    "gender": "男",
    "age": 21,
    "education": "本科",
    "knowledge": "MySQL，C语言基础语法",
    "habits": "早上昏昏欲睡，中午吃完饭犯困，晚上精神百倍",
}


def test_root_endpoint(client):
    resp = client.get("/")
    assert resp.status_code == 200
    body = resp.json()
    assert body["service"]
    assert body["docs"] == "/docs"
    assert body["health"] == "/api/health"


def test_curriculum_endpoint(client):
    resp = client.get("/api/curriculum")
    assert resp.status_code == 200
    body = resp.json()
    assert body["success"] is True
    assert len(body["data"]) == 8


def test_unknown_route_returns_unified_envelope(client):
    resp = client.get("/api/unknown")
    assert resp.status_code == 404
    body = resp.json()
    assert body["success"] is False
    assert body["resultType"] == "error"
    assert body["code"] == "NOT_FOUND"
    assert resp.headers["cache-control"] == "no-store"
    assert resp.headers["x-request-id"]


def test_validation_error_has_invalid_param_code(client):
    resp = client.post("/api/plan", json={**VALID_STUDENT, "age": 5})
    assert resp.status_code == 400
    body = resp.json()
    assert body["code"] == "INVALID_PARAM"
    assert "年龄" in body["message"]


def test_rate_limit_has_code_and_headers(client, monkeypatch):
    monkeypatch.setenv("MOCK_LLM", "1")
    limiter = client.app.state.rate_limiter
    limiter.limit_per_min = 1
    limiter.reset()
    assert client.post("/api/plan", json=VALID_STUDENT).status_code == 200
    resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 429
    body = resp.json()
    assert body["code"] == "RATE_LIMITED"
    assert "频繁" in body["message"]
    assert resp.headers["cache-control"] == "no-store"
    assert resp.headers["x-request-id"]


def test_rate_limiter_store_is_bounded():
    limiter = RateLimiter(limit_per_min=10, max_clients=2)
    for key in ("a", "b", "c"):
        limiter.is_limited(key)
    assert limiter.client_count() == 2
    assert limiter.is_limited("a") is False
    assert limiter.client_count() == 2


def test_rate_limiter_window_resets():
    limiter = RateLimiter(limit_per_min=1, window_seconds=0.01)
    assert limiter.is_limited("client") is False
    assert limiter.is_limited("client") is True
    time.sleep(0.02)
    assert limiter.is_limited("client") is False


def test_request_id_header_is_present(client):
    resp = client.get("/api/health")
    request_id = resp.headers.get("x-request-id")
    assert request_id
    assert len(request_id) == 32


def test_request_logs_include_request_id(client, caplog):
    with caplog.at_level(logging.INFO, logger="learning-plan"):
        client.get("/api/health")
    request_records = [
        record for record in caplog.records
        if record.name == "learning-plan" and getattr(record, "event", "") == "request"
    ]
    assert request_records
    assert all(getattr(record, "request_id", "-") != "-" for record in request_records)
    assert request_records[-1].http_status == 200


def test_plan_logs_do_not_contain_student_name(client, monkeypatch, caplog):
    monkeypatch.setenv("MOCK_LLM", "1")
    with caplog.at_level(logging.INFO, logger="learning-plan"):
        resp = client.post("/api/plan", json=VALID_STUDENT)
    assert resp.status_code == 200
    assert all("小明" not in record.getMessage() for record in caplog.records)
    plan_start = [
        record for record in caplog.records
        if record.name == "learning-plan" and getattr(record, "event", "") == "plan_start"
    ]
    assert plan_start
    assert plan_start[0].plan_gender == "男"
    assert plan_start[0].plan_age == 21
    assert plan_start[0].plan_education == "本科"
    assert plan_start[0].prompt_chars > 0


def test_json_formatter_outputs_structured_fields():
    record = logging.LogRecord(
        name="learning-plan",
        level=logging.INFO,
        pathname=__file__,
        lineno=1,
        msg="hello",
        args=(),
        exc_info=None,
    )
    record.request_id = "rid"
    record.event = "test_event"
    record.http_status = 200
    payload = json.loads(JsonFormatter().format(record))
    assert payload["level"] == "INFO"
    assert payload["message"] == "hello"
    assert payload["request_id"] == "rid"
    assert payload["event"] == "test_event"
    assert payload["http_status"] == 200


def test_unexpected_error_handler_returns_internal_envelope():
    scope = {
        "type": "http",
        "method": "GET",
        "path": "/api/boom",
        "headers": [],
        "query_string": b"",
        "scheme": "http",
        "server": ("testserver", 80),
        "state": {},
    }
    request = Request(scope)
    request.state.request_id = "rid"
    response = asyncio.run(handle_unexpected_error(request, RuntimeError("boom")))
    assert response.status_code == 500
    body = json.loads(response.body)
    assert body["success"] is False
    assert body["code"] == "INTERNAL"
    assert response.headers["x-request-id"] == "rid"
    assert response.headers["cache-control"] == "no-store"
