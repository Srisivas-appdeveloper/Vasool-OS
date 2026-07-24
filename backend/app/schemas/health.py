from enum import StrEnum

from app.schemas.common import ApiModel


class HealthStatus(StrEnum):
    OK = "ok"
    DEGRADED = "degraded"


class LivenessResponse(ApiModel):
    status: HealthStatus = HealthStatus.OK
    service: str
    version: str


class ReadinessResponse(ApiModel):
    status: HealthStatus
    checks: dict[str, bool]
