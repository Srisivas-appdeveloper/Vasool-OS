from fastapi import APIRouter, status

from app.dependencies.security import CurrentPrincipalDependency
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/customers", tags=["customers"])


class CustomerResponse(ApiModel):
    id: str
    customer_code: str = ""
    full_name: str = ""
    phone: str | None = None
    email: str | None = None
    status: str = "active"
    business_id: str = ""
    outstanding_amount_minor: int = 0
    currency: str = "INR"
    created_at: str = ""
    updated_at: str = ""


class CustomerListResponse(ApiModel):
    items: list[CustomerResponse] = []
    total: int = 0
    page: int = 1
    page_size: int = 100


@router.get("")
async def list_customers(
    principal: CurrentPrincipalDependency,
    page: int = 1,
    page_size: int = 100,
    search: str | None = None,
) -> ApiResponse[CustomerListResponse]:
    """Return paginated list of customers."""
    return ApiResponse(data=CustomerListResponse())


@router.get("/{customer_id}")
async def get_customer(
    customer_id: str,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[CustomerResponse]:
    """Return a single customer by ID."""
    return ApiResponse(
        data=CustomerResponse(id=customer_id, business_id=principal.business_id or "")
    )


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_customer(
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[CustomerResponse]:
    """Create a new customer."""
    import uuid
    from datetime import datetime, timezone

    now = datetime.now(timezone.utc).isoformat()
    return ApiResponse(
        data=CustomerResponse(
            id=str(uuid.uuid4()),
            customer_code=payload.get("customer_code", ""),
            full_name=payload.get("full_name", ""),
            phone=payload.get("phone"),
            email=payload.get("email"),
            status=payload.get("status", "active"),
            business_id=principal.business_id or "",
            created_at=now,
            updated_at=now,
        )
    )


@router.put("/{customer_id}")
async def update_customer(
    customer_id: str,
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[CustomerResponse]:
    """Update an existing customer."""
    from datetime import datetime, timezone

    now = datetime.now(timezone.utc).isoformat()
    return ApiResponse(
        data=CustomerResponse(
            id=customer_id,
            customer_code=payload.get("customer_code", ""),
            full_name=payload.get("full_name", ""),
            phone=payload.get("phone"),
            email=payload.get("email"),
            status=payload.get("status", "active"),
            business_id=principal.business_id or "",
            updated_at=now,
        )
    )


@router.delete("/{customer_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_customer(
    customer_id: str,
    principal: CurrentPrincipalDependency,
) -> None:
    """Soft-delete a customer."""
    return None
