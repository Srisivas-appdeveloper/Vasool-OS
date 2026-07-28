from datetime import UTC, date, datetime
from typing import Any
from uuid import UUID

from fastapi import APIRouter

from app.core.errors import NotFoundError
from app.dependencies.security import CurrentPrincipalDependency, Principal
from app.dependencies.services import (
    CollectionRepositoryDependency,
    CustomerRepositoryDependency,
    LoanRepositoryDependency,
)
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


def _require_business_id(principal: Principal) -> UUID:
    if not principal.business_id:
        raise NotFoundError("No business is associated with this account.")
    return UUID(principal.business_id)


@router.get("/summary")
async def get_summary(
    principal: CurrentPrincipalDependency,
    customer_repository: CustomerRepositoryDependency,
    loan_repository: LoanRepositoryDependency,
    collection_repository: CollectionRepositoryDependency,
) -> ApiResponse[DashboardSummaryResponse]:
    """Return the dashboard KPI summary computed from persisted data."""
    business_id = _require_business_id(principal)
    today = date.today()
    month_start = today.replace(day=1)

    active_customers = await customer_repository.count_active_for_business(business_id)
    loan_summary = await loan_repository.summary_for_business(business_id)
    collection_summary = await collection_repository.summary_for_business(
        business_id, today=today, month_start=month_start
    )

    return ApiResponse(
        data=DashboardSummaryResponse(
            today_collected_minor=int(
                collection_summary["today_collected_minor"]
            ),
            today_pending_minor=int(collection_summary["today_pending_minor"]),
            total_active_customers=active_customers,
            outstanding_amount_minor=loan_summary["outstanding_amount_minor"],
            collections_this_month_minor=int(
                collection_summary["collections_this_month_minor"]
            ),
            success_rate_percentage=float(
                collection_summary["success_rate_percentage"]
            ),
            active_loans_count=loan_summary["active_loans_count"],
            completed_loans_count=loan_summary["completed_loans_count"],
        )
    )


@router.get("/activity")
async def get_recent_activity(
    principal: CurrentPrincipalDependency,
    customer_repository: CustomerRepositoryDependency,
    collection_repository: CollectionRepositoryDependency,
) -> ApiResponse[list[ActivityItemResponse]]:
    """Return recent business activity (newest customers and payments)."""
    business_id = _require_business_id(principal)
    customers = await customer_repository.list_for_business(
        business_id, offset=0, limit=10
    )
    collections = await collection_repository.list_for_business(
        business_id, offset=0, limit=10
    )

    events: list[ActivityItemResponse] = []
    for customer in customers:
        events.append(
            ActivityItemResponse(
                id=f"customer-{customer.id}",
                title="Customer added",
                description=customer.full_name,
                timestamp=_iso(customer.created_at),
                type="customer",
                is_success=True,
            )
        )
    for collection in collections:
        paid = collection.status == "paid"
        events.append(
            ActivityItemResponse(
                id=f"collection-{collection.id}",
                title="Payment collected" if paid else "Collection scheduled",
                description=(
                    f"₹{collection.paid_amount_minor / 100:.2f}"
                    if paid
                    else f"Due ₹{collection.due_amount_minor / 100:.2f}"
                ),
                timestamp=_iso(collection.payment_date or collection.created_at),
                type="collection",
                is_success=paid,
            )
        )

    events.sort(key=lambda item: item.timestamp, reverse=True)
    return ApiResponse(data=events[:10])


def _iso(value: datetime | Any) -> str:
    if isinstance(value, datetime):
        if value.tzinfo is None:
            value = value.replace(tzinfo=UTC)
        return value.isoformat()
    return str(value)
