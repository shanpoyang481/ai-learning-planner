"""Compatibility entry point for `uvicorn app:app`."""

from learning_plan.main import app

__all__ = ["app"]

if __name__ == "__main__":
    import uvicorn

    uvicorn.run("app:app", host="0.0.0.0", port=8000, reload=True)
