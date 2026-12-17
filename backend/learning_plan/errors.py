from __future__ import annotations

import logging

from fastapi import Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse, Response
from starlette.exceptions import HTTPException as StarletteHTTPException

from .error_codes import ErrorCode
from .schemas import FIELD_LABELS, make_response

logger = logging.getLogger("learning-plan")


def apply_common_headers(request: Request, response: Response) -> Response:
    request_id = getattr(request.state, "request_id", None)
    if request_id:
        response.headers["X-Request-ID"] = request_id
    response.headers.setdefault("X-Content-Type-Options", "nosniff")
    response.headers.setdefault("Referrer-Policy", "no-referrer")
    if request.url.path.startswith("/api/"):
        response.headers["Cache-Control"] = "no-store"
    return response


def json_error(
    status_code: int,
    message: str,
    code: ErrorCode = ErrorCode.INTERNAL,
    request: Request | None = None,
) -> JSONResponse:
    response = JSONResponse(
        status_code=status_code,
        content=make_response(False, "error", message, code=code),
    )
    if request is not None:
        apply_common_headers(request, response)
    return response


async def handle_validation_error(request: Request, exc: RequestValidationError) -> JSONResponse:
    errors = exc.errors()
    if errors:
        first = errors[0]
        field = str(first.get("loc", ["", ""])[-1])
        label = FIELD_LABELS.get(field, field)
        if first.get("type") == "missing":
            message = f"缺少必填项：{label}"
        elif field == "age":
            message = "年龄需要填写数字，且在 10-80 岁之间"
        else:
            message = f"{label}格式不正确，请检查后重试"
    else:
        message = "请求参数不正确"
    return json_error(400, message, ErrorCode.INVALID_PARAM, request)


async def handle_http_exception(request: Request, exc: StarletteHTTPException) -> JSONResponse:
    if exc.status_code == 404:
        return json_error(404, "接口不存在", ErrorCode.NOT_FOUND, request)
    message = str(exc.detail) if exc.detail else "请求失败"
    return json_error(exc.status_code, message, ErrorCode.HTTP_ERROR, request)


async def handle_unexpected_error(request: Request, exc: Exception) -> JSONResponse:
    logger.exception("unhandled request error", extra={"event": "unexpected_error"})
    return json_error(500, "服务器内部错误，请稍后重试", ErrorCode.INTERNAL, request)
