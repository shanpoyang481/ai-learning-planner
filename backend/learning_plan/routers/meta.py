from __future__ import annotations

from typing import Any

from fastapi import APIRouter

from ..domain.curriculum import CURRICULUM
from ..services.llm import llm_status

router = APIRouter()


@router.get("/")
async def root() -> dict[str, Any]:
    return {"service": "AI 学习规划师后端", "docs": "/docs", "health": "/api/health"}


@router.get("/api/health")
async def health() -> dict[str, Any]:
    return {
        "status": "ok",
        "service": "learning-plan-backend",
        "curriculumCount": len(CURRICULUM),
        "llm": llm_status(),
    }


@router.get("/api/curriculum")
async def curriculum() -> dict[str, Any]:
    return {"success": True, "data": CURRICULUM}
