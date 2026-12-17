from __future__ import annotations

from fastapi import APIRouter, Depends, Request
from fastapi.responses import JSONResponse

from ..dependencies import get_rate_limiter
from ..schemas import StudentInfo
from ..security.rate_limit import RateLimiter
from ..services.plan_service import PlanServiceResult, create_plan

router = APIRouter(prefix="/api", tags=["plan"])


@router.post("/plan")
async def create_plan_endpoint(
    student: StudentInfo,
    request: Request,
    limiter: RateLimiter = Depends(get_rate_limiter),
) -> JSONResponse:
    client_key = request.client.host if request.client else "unknown"
    result: PlanServiceResult = await create_plan(student, client_key, limiter)
    return JSONResponse(status_code=result.status_code, content=result.body)
