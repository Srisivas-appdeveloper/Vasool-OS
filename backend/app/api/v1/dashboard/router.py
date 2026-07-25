from fastapi import APIRouter

from app.dependencies.security import CurrentPrincipalDependency
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


class DashboardSummaryResponse(ApiModel):
    today_collected_minor: int = 0
    today_pending_minor: int = 0
    total_active_customers: int = 0
    outstanding_amount_minor: int = 0
    collections_this_month_minor: int = 0
    success_rate_percentage: float = 0.0
    active_loans_count: int = 0
    completed_loans_count: int = 0


class ActivityItemResponse(ApiModel):
    id: str
    title: str
    description: str
    timestamp: str
    type: str
    is_success: bool = True


@router.get("/summary")
async def get_summary(
    principal: CurrentPrincipalDependency,
) -> ApiResponse[DashboardSummaryResponse]:
    """Return high-level dashboard KPI summary."""
    return ApiResponse(data=DashboardSummaryResponse())


@router.get("/activity")
async def get_recent_activity(
    principal: CurrentPrincipalDependency,
) -> ApiResponse[list[ActivityItemResponse]]:
    """Return recent business activity feed."""
    return ApiResponse(data=[])
