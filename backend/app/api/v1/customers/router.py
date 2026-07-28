from typing import Any
from uuid import UUID, uuid4

from fastapi import APIRouter, status

from app.api.v1.payloads import (
    first,
    parse_date,
    parse_datetime,
    parse_int,
    parse_str,
    parse_uuid,
)
from app.core.errors import NotFoundError, ValidationError
from app.dependencies.security import CurrentPrincipalDependency, Principal
from app.dependencies.services import (
    CustomerRepositoryDependency,
    LoanRepositoryDependency,
)
from app.models.customer import Customer, Loan
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/customers", tags=["customers"])


class CustomerListResponse(ApiModel):
    items: list[dict[str, Any]] = []
    total: int = 0
    page: int = 1
    page_size: int = 100


def _require_business_id(principal: Principal) -> UUID:
    if not principal.business_id:
        raise NotFoundError("No business is associated with this account.")
    return UUID(principal.business_id)


def _loan_from_document(
    business_id: UUID,
    customer_id: UUID,
    loan_doc: dict[str, Any],
) -> Loan:
    return Loan(
        id=uuid4(),
        business_id=business_id,
        customer_id=customer_id,
        loan_amount_minor=parse_int(
            first(loan_doc, "loanAmountMinor", "loan_amount_minor"),
            "loan.loanAmountMinor",
        ),
        interest_type=parse_str(
            first(loan_doc, "interestType", "interest_type"), default="none"
        ),
        interest_rate_basis_points=parse_int(
            first(loan_doc, "interestRateBasisPoints", "interest_rate_basis_points"),
            "loan.interestRateBasisPoints",
        ),
        start_date=parse_date(
            first(loan_doc, "startDate", "start_date"), "loan.startDate"
        ),
        end_date=parse_date(first(loan_doc, "endDate", "end_date"), "loan.endDate"),
        collection_type=parse_str(
            first(loan_doc, "collectionType", "collection_type"), default="daily"
        ),
        collection_amount_minor=parse_int(
            first(loan_doc, "collectionAmountMinor", "collection_amount_minor"),
            "loan.collectionAmountMinor",
        ),
        outstanding_amount_minor=parse_int(
            first(loan_doc, "outstandingAmountMinor", "outstanding_amount_minor"),
            "loan.outstandingAmountMinor",
        ),
        total_paid_minor=parse_int(
            first(loan_doc, "totalPaidMinor", "total_paid_minor"),
            "loan.totalPaidMinor",
        ),
        balance_minor=parse_int(
            first(loan_doc, "balanceMinor", "balance_minor"), "loan.balanceMinor"
        ),
        payload=loan_doc,
    )


def _customer_from_document(
    business_id: UUID,
    customer_id: UUID,
    document: dict[str, Any],
) -> Customer:
    full_name = parse_str(first(document, "fullName", "full_name")).strip()
    if not full_name:
        raise ValidationError("'fullName' is required.")
    loan_doc = document.get("loan")
    outstanding = 0
    if isinstance(loan_doc, dict):
        outstanding = parse_int(
            first(loan_doc, "outstandingAmountMinor", "outstanding_amount_minor"),
            "loan.outstandingAmountMinor",
        )
    return Customer(
        id=customer_id,
        business_id=business_id,
        customer_code=parse_str(first(document, "customerCode", "customer_code")),
        full_name=full_name,
        mobile_number=parse_str(
            first(document, "mobileNumber", "mobile_number", "phone")
        ),
        status=parse_str(first(document, "status"), default="active"),
        outstanding_amount_minor=outstanding,
        payload=document,
        deleted_at=parse_datetime(
            first(document, "deletedAt", "deleted_at"), "deletedAt"
        ),
    )


async def _persist_customer_document(
    payload: dict[str, Any],
    principal: Principal,
    customer_repository: CustomerRepositoryDependency,
    loan_repository: LoanRepositoryDependency,
    *,
    path_customer_id: str | None = None,
) -> dict[str, Any]:
    """Upsert a customer document (and its embedded loan) into PostgreSQL."""
    business_id = _require_business_id(principal)
    document = dict(payload)
    document.pop("idempotencyKey", None)
    customer_id = (
        parse_uuid(path_customer_id, "customer_id")
        if path_customer_id
        else parse_uuid(first(document, "id"), "id")
    )
    document["id"] = str(customer_id)

    customer = _customer_from_document(business_id, customer_id, document)
    await customer_repository.save(customer)

    loan_doc = document.get("loan")
    if isinstance(loan_doc, dict):
        await loan_repository.save_for_customer(
            _loan_from_document(business_id, customer_id, loan_doc)
        )
    return document


@router.get("")
async def list_customers(
    principal: CurrentPrincipalDependency,
    customer_repository: CustomerRepositoryDependency,
    page: int = 1,
    page_size: int = 100,
    search: str | None = None,
) -> ApiResponse[CustomerListResponse]:
    """Return the paginated list of customers for this business."""
    business_id = _require_business_id(principal)
    offset = (max(page, 1) - 1) * page_size
    customers = await customer_repository.list_for_business(
        business_id,
        offset=offset,
        limit=page_size,
        search=search,
    )
    total = await customer_repository.count_for_business(business_id, search=search)
    return ApiResponse(
        data=CustomerListResponse(
            items=[customer.payload for customer in customers],
            total=total,
            page=page,
            page_size=page_size,
        )
    )


@router.get("/{customer_id}")
async def get_customer(
    customer_id: str,
    principal: CurrentPrincipalDependency,
    customer_repository: CustomerRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Return a single customer by ID."""
    business_id = _require_business_id(principal)
    customer = await customer_repository.get_for_business(
        business_id, parse_uuid(customer_id, "customer_id")
    )
    if customer is None or customer.deleted_at is not None:
        raise NotFoundError("Customer not found.")
    return ApiResponse(data=customer.payload)


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_customer(
    payload: dict[str, Any],
    principal: CurrentPrincipalDependency,
    customer_repository: CustomerRepositoryDependency,
    loan_repository: LoanRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Create a customer. Upsert-by-id makes sync retries idempotent."""
    document = await _persist_customer_document(
        payload, principal, customer_repository, loan_repository
    )
    return ApiResponse(data=document)


@router.put("/{customer_id}")
async def update_customer(
    customer_id: str,
    payload: dict[str, Any],
    principal: CurrentPrincipalDependency,
    customer_repository: CustomerRepositoryDependency,
    loan_repository: LoanRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Update a customer (upserted if the id is not on the server yet)."""
    document = await _persist_customer_document(
        payload,
        principal,
        customer_repository,
        loan_repository,
        path_customer_id=customer_id,
    )
    return ApiResponse(data=document)


@router.delete("/{customer_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_customer(
    customer_id: str,
    principal: CurrentPrincipalDependency,
    customer_repository: CustomerRepositoryDependency,
) -> None:
    """Soft-delete a customer so the tombstone still syncs to other devices."""
    from datetime import UTC, datetime

    business_id = _require_business_id(principal)
    customer = await customer_repository.get_for_business(
        business_id, parse_uuid(customer_id, "customer_id")
    )
    if customer is None:
        raise NotFoundError("Customer not found.")
    now = datetime.now(UTC)
    customer.deleted_at = now
    customer.status = "inactive"
    document = dict(customer.payload)
    document["deletedAt"] = now.isoformat()
    document["status"] = "inactive"
    customer.payload = document
    await customer_repository.save(customer)
    return None


@router.get("/{customer_id}/loans")
async def get_customer_loans(
    customer_id: str,
    principal: CurrentPrincipalDependency,
    loan_repository: LoanRepositoryDependency,
) -> ApiResponse[list[dict[str, Any]]]:
    """Return the loan belonging to a customer (one per customer)."""
    business_id = _require_business_id(principal)
    loan = await loan_repository.get_for_customer(
        business_id, parse_uuid(customer_id, "customer_id")
    )
    items = [] if loan is None else [_loan_document(loan)]
    return ApiResponse(data=items)


def _loan_document(loan: Loan) -> dict[str, Any]:
    document = dict(loan.payload)
    document["id"] = str(loan.id)
    document["customerId"] = str(loan.customer_id)
    return document
