from __future__ import annotations

import logging
from dataclasses import dataclass
from typing import Any

from ..domain.curriculum import EDUCATION_OPTIONS, REJECT_MESSAGE, STARTER_STEPS
from ..error_codes import ErrorCode
from ..schemas import StudentInfo, make_response
from ..security.rate_limit import RateLimiter
from .llm import LLMError, generate_study_plan
from .prompt_builder import build_user_prompt

logger = logging.getLogger("learning-plan")


@dataclass
class PlanServiceResult:
    status_code: int
    body: dict[str, Any]


def _error(
    message: str,
    status_code: int = 400,
    code: ErrorCode = ErrorCode.INVALID_PARAM,
) -> PlanServiceResult:
    return PlanServiceResult(
        status_code=status_code,
        body=make_response(False, "error", message, code=code),
    )


async def create_plan(student: StudentInfo, client_key: str, limiter: RateLimiter) -> PlanServiceResult:
    if limiter.is_limited(client_key):
        return _error("请求过于频繁，请稍等一分钟再试", 429, ErrorCode.RATE_LIMITED)

    name = student.name.strip()
    gender = student.gender.strip()
    education = student.education.strip()
    knowledge = student.knowledge.strip()
    habits = student.habits.strip()

    if education not in EDUCATION_OPTIONS:
        return _error(f"学历需为以下选项之一：{'、'.join(EDUCATION_OPTIONS)}")

    if education == "其他":
        logger.info(
            "starter advice returned",
            extra={"event": "starter_advice", "plan_education": education},
        )
        body = make_response(True, "rejected", REJECT_MESSAGE)
        body["starterSteps"] = STARTER_STEPS
        return PlanServiceResult(status_code=200, body=body)

    if not name:
        return _error("请填写姓名")
    if len(name) > 30:
        return _error("姓名不能超过 30 个字")
    if gender not in {"男", "女", "其他"}:
        return _error("请选择性别")
    if not (10 <= student.age <= 80):
        return _error("年龄需在 10-80 岁之间")
    if not knowledge:
        return _error("请填写知识基础，零基础可填写「0基础」")
    if not habits:
        return _error("请填写学习习惯")
    if len(knowledge) > 500 or len(habits) > 500:
        return _error("知识基础和学习习惯均不能超过 500 字")

    payload = {
        "name": name,
        "gender": gender,
        "age": student.age,
        "education": education,
        "knowledge": knowledge,
        "habits": habits,
    }

    prompt = build_user_prompt(payload)
    logger.info(
        "plan generation started",
        extra={
            "event": "plan_start",
            "plan_gender": gender,
            "plan_age": student.age,
            "plan_education": education,
            "prompt_chars": len(prompt),
        },
    )

    try:
        result = await generate_study_plan(payload)
    except LLMError as exc:
        logger.warning(
            "llm request failed",
            extra={"event": "llm_error", "error_code": exc.code.value},
        )
        return _error(str(exc), 502, exc.code)
    except Exception:  # noqa: BLE001
        logger.exception("unexpected plan error", extra={"event": "unexpected_error"})
        return _error("服务器内部错误，请稍后重试", 500, ErrorCode.INTERNAL)

    stages = len(result.plan.get("stages", []))
    logger.info(
        "plan generated",
        extra={"event": "plan_generated", "stages": stages},
    )
    return PlanServiceResult(
        status_code=200,
        body=make_response(True, "plan", "学习计划生成成功", result.plan),
    )
