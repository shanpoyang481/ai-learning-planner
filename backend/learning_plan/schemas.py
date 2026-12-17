from __future__ import annotations

from typing import Any

from pydantic import BaseModel, Field

from .error_codes import ErrorCode

FIELD_LABELS = {
    "name": "姓名",
    "gender": "性别",
    "age": "年龄",
    "education": "学历",
    "knowledge": "知识基础",
    "habits": "学习习惯",
}


class StudentInfo(BaseModel):
    name: str = Field(max_length=30)
    gender: str = Field(max_length=10)
    age: int
    education: str = Field(max_length=20)
    knowledge: str = Field(max_length=500)
    habits: str = Field(max_length=500)


def make_response(
    success: bool,
    result_type: str,
    message: str,
    plan: dict[str, Any] | None = None,
    code: ErrorCode = ErrorCode.OK,
) -> dict[str, Any]:
    return {
        "success": success,
        "resultType": result_type,
        "message": message,
        "plan": plan,
        "code": code.value,
    }
