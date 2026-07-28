from typing import Any
from uuid import UUID

from fastapi import APIRouter
from pydantic import Field

from app.api.v1.payloads import parse_uuid
from app.core.errors import NotFoundError
from app.dependencies.security import CurrentPrincipalDependency, Principal
from app.dependencies.services import LoanRepositoryDependency
from app.models.customer import Loan
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/loans", tags=["loans"])


class LoanListResponse(ApiModel):
    items: list[dict[str, Any]] = Field(default_factory=list)
    total: int = 0
    page: int = 1
    page_size: int = 100


def _require_business_id(principal: Principal) -> UUID:
    if not principal.business_id:
        raise NotFoundError("No business is associated with this account.")
    return UUID(principal.business_id)


def _loan_document(loan: Loan) -> dict[str, Any]:
    document = dict(loan.payload)
    document["id"] = str(loan.id)
    document["customerId"] = str(loan.customer_id)
    return document


@router.get("")
async def list_loans(
    principal: CurrentPrincipalDependency,
    loan_repository: LoanRepositoryDependency,
    page: int = 1,
    page_size: int = 100,
) -> ApiResponse[LoanListResponse]:
    """Return the paginated list of loans for this business."""
    business_id = _require_business_id(principal)
    offset = (max(page, 1) - 1) * page_size
    loans = await loan_repository.list_for_business(business_id, offset=offset, limit=page_size)
    return ApiResponse(
        data=LoanListResponse(
            items=[_loan_document(loan) for loan in loans],
            total=len(loans),
            page=page,
            page_size=page_size,
        )
    )


@router.get("/{loan_id}")
async def get_loan(
    loan_id: str,
    principal: CurrentPrincipalDependency,
    loan_repository: LoanRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Return a single loan by ID."""
    business_id = _require_business_id(principal)
    loan = await loan_repository.get(parse_uuid(loan_id, "loan_id"))
    if loan is None or loan.business_id != business_id:
        raise NotFoundError("Loan not found.")
    return ApiResponse(data=_loan_document(loan))
