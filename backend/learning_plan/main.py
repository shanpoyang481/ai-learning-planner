from __future__ import annotations

import logging
import time
import uuid
from pathlib import Path

from dotenv import load_dotenv
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from starlette.exceptions import HTTPException as StarletteHTTPException

from .config import load_settings
from .error_codes import ErrorCode
from .errors import (
    apply_common_headers,
    handle_http_exception,
    handle_unexpected_error,
    handle_validation_error,
    json_error,
)
from .logging_setup import request_id_var, setup_logging
from .routers import meta, plan
from .security.rate_limit import RateLimiter

load_dotenv(Path(__file__).resolve().parent.parent / ".env")
setup_logging()

logger = logging.getLogger("learning-plan")


def create_app() -> FastAPI:
    settings = load_settings()
    app = FastAPI(
        title="AI 学习规划师后端",
        description="接收鸿蒙端提交的学生信息，校验后结合固定课程安排调用大模型生成个性化学习计划。",
        version="1.0.0",
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.middleware("http")
    async def request_context_middleware(request: Request, call_next):
        request_id = uuid.uuid4().hex
        request.state.request_id = request_id
        token = request_id_var.set(request_id)
        started = time.perf_counter()
        status_code = 500
        try:
            try:
                response = await call_next(request)
            except Exception:
                logger.exception("unhandled request error", extra={"event": "unexpected_error"})
                response = json_error(500, "服务器内部错误，请稍后重试", ErrorCode.INTERNAL, request)
            status_code = response.status_code
            apply_common_headers(request, response)
            return response
        finally:
            duration_ms = round((time.perf_counter() - started) * 1000, 2)
            logger.info(
                "request completed",
                extra={
                    "event": "request",
                    "http_method": request.method,
                    "http_path": request.url.path,
                    "http_status": status_code,
                    "duration_ms": duration_ms,
                    "client": request.client.host if request.client else "unknown",
                },
            )
            request_id_var.reset(token)

    app.add_exception_handler(RequestValidationError, handle_validation_error)
    app.add_exception_handler(StarletteHTTPException, handle_http_exception)
    app.add_exception_handler(Exception, handle_unexpected_error)
    app.include_router(meta.router)
    app.include_router(plan.router)
    app.state.settings = settings
    app.state.rate_limiter = RateLimiter(settings.rate_limit_per_min)
    return app


app = create_app()
