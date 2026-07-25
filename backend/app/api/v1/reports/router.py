from datetime import date
from typing import Annotated

from fastapi import APIRouter, Depends, Query

from app.dependencies.security import CurrentPrincipalDependency
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/reports", tags=["reports"])


class ReportSummaryResponse(ApiModel):
    total_amount_collected_minor: int = 0
    outstanding_amount_minor: int = 0
    total_collections: int = 0
    collection_success_rate_percent: float = 0.0
    total_customers: int = 0
    active_customers: int = 0
    period_label: str = ""


class OutstandingEntryResponse(ApiModel):
    customer_id: str
    customer_name: str
    outstanding_amount_minor: int
    currency: str = "INR"


class CashSummaryEntryResponse(ApiModel):
    business_date: str
    total_collected_minor: int
    collection_count: int
    currency: str = "INR"


class CollectorPerformanceResponse(ApiModel):
    collector_id: str | None = None
    collector_name: str = "Unassigned"
    total_collected_minor: int = 0
    collection_count: int = 0
    success_rate_percent: float = 0.0


@router.get("/summary")
async def get_summary(
    principal: CurrentPrincipalDependency,
    start_date: Annotated[date, Query()] = None,
    end_date: Annotated[date, Query()] = None,
) -> ApiResponse[ReportSummaryResponse]:
    """Return collection summary for a date range."""
    return ApiResponse(
        data=ReportSummaryResponse(
            total_amount_collected_minor=0,
            outstanding_amount_minor=0,
            total_collections=0,
            collection_success_rate_percent=0.0,
            total_customers=0,
            active_customers=0,
            period_label=f"{start_date} – {end_date}" if start_date and end_date else "",
        )
    )


@router.get("/outstanding")
async def get_outstanding(
    principal: CurrentPrincipalDependency,
    search: str | None = None,
    sort_by: str | None = None,
) -> ApiResponse[list[OutstandingEntryResponse]]:
    """Return list of customers with outstanding balances."""
    return ApiResponse(data=[])


@router.get("/ledger/{customer_id}")
async def get_customer_ledger(
    customer_id: str,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[dict]:
    """Return transaction ledger for a specific customer."""
    return ApiResponse(data={})


@router.get("/cash-summary")
async def get_cash_summary(
    principal: CurrentPrincipalDependency,
    start_date: Annotated[date, Query()] = None,
    end_date: Annotated[date, Query()] = None,
) -> ApiResponse[list[CashSummaryEntryResponse]]:
    """Return daily cash collection summary."""
    return ApiResponse(data=[])


@router.get("/collector-performance")
async def get_collector_performance(
    principal: CurrentPrincipalDependency,
    start_date: Annotated[date, Query()] = None,
    end_date: Annotated[date, Query()] = None,
) -> ApiResponse[list[CollectorPerformanceResponse]]:
    """Return performance stats per collector."""
    return ApiResponse(data=[])
