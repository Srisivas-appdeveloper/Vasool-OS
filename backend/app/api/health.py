from typing import Annotated

from fastapi import APIRouter, Depends, Response, status
from sqlalchemy import text

from app.core.runtime import Runtime
from app.dependencies.runtime import get_runtime
from app.schemas.health import HealthStatus, LivenessResponse, ReadinessResponse

router = APIRouter(tags=["health"])
RuntimeDependency = Annotated[Runtime, Depends(get_runtime)]


@router.get(
    "/health/live",
    summary="Process liveness",
)
async def liveness(runtime: RuntimeDependency) -> LivenessResponse:
    return LivenessResponse(
        service=runtime.settings.app_name,
        version=runtime.settings.app_version,
    )


@router.get(
    "/health/ready",
    summary="Dependency readiness",
)
async def readiness(
    runtime: RuntimeDependency,
    response: Response,
) -> ReadinessResponse:
    checks = {
        "postgres": await _database_ready(runtime),
        "redis": await _redis_ready(runtime),
    }
    ready = all(checks.values())
    if not ready:
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    return ReadinessResponse(
        status=HealthStatus.OK if ready else HealthStatus.DEGRADED,
        checks=checks,
    )


async def _database_ready(runtime: Runtime) -> bool:
    try:
        async with runtime.database.engine.connect() as connection:
            await connection.execute(text("SELECT 1"))
        return True
    except Exception:
        return False


async def _redis_ready(runtime: Runtime) -> bool:
    try:
        return bool(await runtime.redis.ping())
    except Exception:
        return False
