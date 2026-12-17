from __future__ import annotations

from fastapi import Request

from .security.rate_limit import RateLimiter


def get_rate_limiter(request: Request) -> RateLimiter:
    return request.app.state.rate_limiter
