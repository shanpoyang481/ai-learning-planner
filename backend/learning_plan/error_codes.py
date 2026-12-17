from __future__ import annotations

from enum import Enum


class ErrorCode(str, Enum):
    OK = "OK"
    INVALID_PARAM = "INVALID_PARAM"
    RATE_LIMITED = "RATE_LIMITED"
    LLM_NOT_CONFIGURED = "LLM_NOT_CONFIGURED"
    LLM_UPSTREAM = "LLM_UPSTREAM"
    LLM_TIMEOUT = "LLM_TIMEOUT"
    INTERNAL = "INTERNAL"
    NOT_FOUND = "NOT_FOUND"
    HTTP_ERROR = "HTTP_ERROR"
