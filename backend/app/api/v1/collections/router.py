from datetime import UTC, datetime
from typing import Any
from uuid import UUID

from fastapi import APIRouter, status

from app.api.v1.payloads import (
    first,
    parse_date,
    parse_datetime,
    parse_int,
    parse_optional_uuid,
    parse_str,
    parse_uuid,
)
from app.core.errors import NotFoundError
from app.dependencies.security import CurrentPrincipalDependency, Principal
from app.dependencies.services import CollectionRepositoryDependency
from app.models.collection import Collection
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/collections", tags=["collections"])


class CollectionListResponse(ApiModel):
    items: list[dict[str, Any]] = []
    total: int = 0
    page: int = 1
    page_size: int = 100


def _require_business_id(principal: Principal) -> UUID:
    if not principal.business_id:
        raise NotFoundError("No business is associated with this account.")
    return UUID(principal.business_id)


def _collection_from_document(
    business_id: UUID,
    collection_id: UUID,
    document: dict[str, Any],
) -> Collection:
    return Collection(
        id=collection_id,
        business_id=business_id,
        customer_id=parse_optional_uuid(
            first(document, "customerId", "customer_id"), "customerId"
        ),
        collector_id=parse_optional_uuid(
            first(document, "collectorId", "collector_id"), "collectorId"
        ),
        collection_code=parse_str(
            first(document, "collectionCode", "collection_code")
        ),
        status=parse_str(first(document, "status"), default="pending"),
        payment_method=parse_str(
            first(document, "paymentMethod", "payment_method"), default="cash"
        ),
        due_amount_minor=parse_int(
            first(document, "dueAmountMinor", "due_amount_minor", "amount_received_minor"),
            "dueAmountMinor",
        ),
        paid_amount_minor=parse_int(
            first(document, "paidAmountMinor", "paid_amount_minor"),
            "paidAmountMinor",
        ),
        remaining_amount_minor=parse_int(
            first(document, "remainingAmountMinor", "remaining_amount_minor"),
            "remainingAmountMinor",
        ),
        scheduled_date=parse_date(
            first(document, "scheduledDate", "scheduled_date", "business_date"),
            "scheduledDate",
        ),
        payment_date=parse_datetime(
            first(document, "paymentDate", "payment_date", "collected_at"),
            "paymentDate",
        ),
        payload=document,
        deleted_at=parse_datetime(
            first(document, "deletedAt", "deleted_at"), "deletedAt"
        ),
    )


async def _persist_collection_document(
    payload: dict[str, Any],
    principal: Principal,
    collection_repository: CollectionRepositoryDependency,
    *,
    path_collection_id: str | None = None,
) -> dict[str, Any]:
    """Upsert a collection document into PostgreSQL."""
    business_id = _require_business_id(principal)
    document = dict(payload)
    document.pop("idempotencyKey", None)
    collection_id = (
        parse_uuid(path_collection_id, "collection_id")
        if path_collection_id
        else parse_uuid(first(document, "id"), "id")
    )
    document["id"] = str(collection_id)
    collection = _collection_from_document(business_id, collection_id, document)
    await collection_repository.save(collection)
    return document


@router.get("")
async def list_collections(
    principal: CurrentPrincipalDependency,
    collection_repository: CollectionRepositoryDependency,
    page: int = 1,
    page_size: int = 100,
    customer_id: str | None = None,
    date: str | None = None,
) -> ApiResponse[CollectionListResponse]:
    """Return the paginated list of collections for this business."""
    business_id = _require_business_id(principal)
    customer_filter = parse_optional_uuid(customer_id, "customer_id")
    date_filter = parse_date(date, "date") if date else None
    offset = (max(page, 1) - 1) * page_size
    collections = await collection_repository.list_for_business(
        business_id,
        offset=offset,
        limit=page_size,
        customer_id=customer_filter,
        scheduled_date=date_filter,
    )
    total = await collection_repository.count_for_business(
        business_id,
        customer_id=customer_filter,
        scheduled_date=date_filter,
    )
    return ApiResponse(
        data=CollectionListResponse(
            items=[collection.payload for collection in collections],
            total=total,
            page=page,
            page_size=page_size,
        )
    )


@router.get("/{collection_id}")
async def get_collection(
    collection_id: str,
    principal: CurrentPrincipalDependency,
    collection_repository: CollectionRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Return a single collection by ID."""
    business_id = _require_business_id(principal)
    collection = await collection_repository.get_for_business(
        business_id, parse_uuid(collection_id, "collection_id")
    )
    if collection is None or collection.deleted_at is not None:
        raise NotFoundError("Collection not found.")
    return ApiResponse(data=collection.payload)


@router.post("", status_code=status.HTTP_201_CREATED)
async def create_collection(
    payload: dict[str, Any],
    principal: CurrentPrincipalDependency,
    collection_repository: CollectionRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Record a collection. Upsert-by-id makes sync retries idempotent."""
    document = await _persist_collection_document(
        payload, principal, collection_repository
    )
    return ApiResponse(data=document)


@router.put("/{collection_id}")
async def update_collection(
    collection_id: str,
    payload: dict[str, Any],
    principal: CurrentPrincipalDependency,
    collection_repository: CollectionRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Update a collection record (upserted if not on the server yet)."""
    document = await _persist_collection_document(
        payload,
        principal,
        collection_repository,
        path_collection_id=collection_id,
    )
    return ApiResponse(data=document)


@router.delete("/{collection_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_collection(
    collection_id: str,
    principal: CurrentPrincipalDependency,
    collection_repository: CollectionRepositoryDependency,
) -> None:
    """Soft-delete a collection so the tombstone still syncs."""
    business_id = _require_business_id(principal)
    collection = await collection_repository.get_for_business(
        business_id, parse_uuid(collection_id, "collection_id")
    )
    if collection is None:
        raise NotFoundError("Collection not found.")
    now = datetime.now(UTC)
    collection.deleted_at = now
    document = dict(collection.payload)
    document["deletedAt"] = now.isoformat()
    collection.payload = document
    await collection_repository.save(collection)
    return None


@router.post("/{collection_id}/payments", status_code=status.HTTP_201_CREATED)
async def record_payment(
    collection_id: str,
    payload: dict[str, Any],
    principal: CurrentPrincipalDependency,
    collection_repository: CollectionRepositoryDependency,
) -> ApiResponse[dict[str, Any]]:
    """Record a payment against a collection.

    The mobile sync worker posts the full updated collection document, so a
    payment is persisted as an upsert of that document — the paid/remaining
    amounts in the payload are the source of truth.
    """
    document = await _persist_collection_document(
        payload,
        principal,
        collection_repository,
        path_collection_id=collection_id,
    )
    return ApiResponse(data=document)
