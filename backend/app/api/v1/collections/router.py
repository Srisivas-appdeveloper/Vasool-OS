from fastapi import APIRouter, status

from app.dependencies.security import CurrentPrincipalDependency
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/collections", tags=["collections"])


class CollectionResponse(ApiModel):
    id: str
    customer_id: str = ""
    business_id: str = ""
    amount_received_minor: int = 0
    currency: str = "INR"
    payment_method: str = "cash"
    status: str = "recorded"
    collected_at: str = ""
    business_date: str = ""
    note: str | None = None
    created_at: str = ""
    updated_at: str = ""


class CollectionListResponse(ApiModel):
    items: list[CollectionResponse] = []
    total: int = 0
    page: int = 1
    page_size: int = 100


class PaymentResponse(ApiModel):
    id: str
    collection_id: str
    amount_minor: int = 0
    currency: str = "INR"
    payment_method: str = "cash"
    recorded_at: str = ""


@router.get("")
async def list_collections(
    principal: CurrentPrincipalDependency,
    page: int = 1,
    page_size: int = 100,
    customer_id: str | None = None,
    date: str | None = None,
) -> ApiResponse[CollectionListResponse]:
    """Return paginated list of collections."""
    return ApiResponse(data=CollectionListResponse())


@router.get("/{collection_id}")
async def get_collection(
    collection_id: str,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[CollectionResponse]:
    """Return a single collection by ID."""
    return ApiResponse(
        data=CollectionResponse(
            id=collection_id,
            business_id=principal.business_id or "",
        )
    )


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_collection(
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[CollectionResponse]:
    """Record a new collection."""
    import uuid
    from datetime import datetime, timezone

    now = datetime.now(timezone.utc).isoformat()
    return ApiResponse(
        data=CollectionResponse(
            id=str(uuid.uuid4()),
            customer_id=payload.get("customer_id", ""),
            business_id=principal.business_id or "",
            amount_received_minor=payload.get("amount_received_minor", 0),
            currency=payload.get("currency", "INR"),
            payment_method=payload.get("payment_method", "cash"),
            status="recorded",
            collected_at=payload.get("collected_at", now),
            business_date=payload.get("business_date", now[:10]),
            note=payload.get("note"),
            created_at=now,
            updated_at=now,
        )
    )


@router.put("/{collection_id}")
async def update_collection(
    collection_id: str,
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[CollectionResponse]:
    """Update a collection record."""
    from datetime import datetime, timezone

    now = datetime.now(timezone.utc).isoformat()
    return ApiResponse(
        data=CollectionResponse(
            id=collection_id,
            business_id=principal.business_id or "",
            updated_at=now,
        )
    )


@router.post("/{collection_id}/payments", status_code=status.HTTP_201_CREATED)
async def record_payment(
    collection_id: str,
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[PaymentResponse]:
    """Record a payment against a collection."""
    import uuid
    from datetime import datetime, timezone

    now = datetime.now(timezone.utc).isoformat()
    return ApiResponse(
        data=PaymentResponse(
            id=str(uuid.uuid4()),
            collection_id=collection_id,
            amount_minor=payload.get("amount_minor", 0),
            currency=payload.get("currency", "INR"),
            payment_method=payload.get("payment_method", "cash"),
            recorded_at=now,
        )
    )
