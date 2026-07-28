from datetime import UTC, date, datetime
from http import HTTPStatus
from typing import cast
from uuid import UUID, uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.config import Settings
from app.dependencies.services import get_collection_repository
from app.models.collection import Collection
from app.security.jwt import TokenService

BUSINESS_ID = uuid4()
COLLECTION_ID = uuid4()
CUSTOMER_ID = uuid4()
PAID_AMOUNT_MINOR = 10000


def _bearer_header(settings: Settings) -> dict[str, str]:
    pair, _ = TokenService(settings).create_pair(
        subject=str(uuid4()),
        roles=["collector"],
        business_id=str(BUSINESS_ID),
        device_id="device-1",
    )
    return {"Authorization": f"Bearer {pair.access_token}"}


def _collection_payload(**overrides: object) -> dict[str, object]:
    payload: dict[str, object] = {
        "id": str(COLLECTION_ID),
        "collectionCode": "COL-20260728-ABC123",
        "customerId": str(CUSTOMER_ID),
        "scheduledDate": "2026-07-28T00:00:00.000Z",
        "dueAmountMinor": PAID_AMOUNT_MINOR,
        "paidAmountMinor": PAID_AMOUNT_MINOR,
        "remainingAmountMinor": 0,
        "status": "paid",
        "paymentMethod": "cash",
        "collectorId": str(uuid4()),
        "notes": "",
        "syncStatus": "pending",
        "createdAt": "2026-07-28T10:05:00.000Z",
        "updatedAt": "2026-07-28T10:05:00.000Z",
        "paymentDate": "2026-07-28T10:05:00.000Z",
        "idempotencyKey": "pay_test_123",
    }
    payload.update(overrides)
    return payload


class _FakeCollectionRepository:
    def __init__(self) -> None:
        self.collections: dict[UUID, Collection] = {}

    async def get_for_business(self, business_id: UUID, collection_id: UUID) -> Collection | None:
        collection = self.collections.get(collection_id)
        if collection is None or collection.business_id != business_id:
            return None
        return collection

    async def list_for_business(
        self,
        business_id: UUID,
        *,
        offset: int = 0,
        limit: int = 100,
        customer_id: UUID | None = None,
        scheduled_date: date | None = None,
        include_deleted: bool = False,
    ) -> list[Collection]:
        matches = [
            collection
            for collection in self.collections.values()
            if collection.business_id == business_id
            and (include_deleted or collection.deleted_at is None)
            and (customer_id is None or collection.customer_id == customer_id)
            and (scheduled_date is None or collection.scheduled_date == scheduled_date)
        ]
        return matches[offset : offset + limit]

    async def count_for_business(
        self,
        business_id: UUID,
        *,
        customer_id: UUID | None = None,
        scheduled_date: date | None = None,
        include_deleted: bool = False,
    ) -> int:
        return len(
            await self.list_for_business(
                business_id,
                customer_id=customer_id,
                scheduled_date=scheduled_date,
                include_deleted=include_deleted,
                limit=100000,
            )
        )

    async def save(self, collection: Collection) -> Collection:
        now = datetime.now(UTC)
        if collection.created_at is None:
            collection.created_at = now
        collection.updated_at = now
        self.collections[collection.id] = collection
        return collection

    async def summary_for_business(
        self, business_id: UUID, *, today: date, month_start: date
    ) -> dict[str, int | float]:
        matches = [
            collection
            for collection in self.collections.values()
            if collection.business_id == business_id and collection.deleted_at is None
        ]
        paid_count = len([c for c in matches if c.status == "paid"])
        today_collected = sum(
            c.paid_amount_minor for c in matches if c.scheduled_date == today
        )
        today_pending = sum(
            c.remaining_amount_minor
            for c in matches
            if c.scheduled_date == today and c.status in ("pending", "partial", "missed")
        )
        today_target = today_collected + today_pending
        pending_statuses = ("pending", "partial", "missed")
        return {
            "today_target_minor": today_target,
            "today_collected_minor": today_collected,
            "today_pending_minor": today_pending,
            "progress_percentage": (
                today_collected / today_target * 100.0 if today_target else 0.0
            ),
            "collection_rate": (
                today_collected / today_target * 100.0 if today_target else 0.0
            ),
            "today_pending_customers_count": len(
                {
                    c.customer_id
                    for c in matches
                    if c.scheduled_date == today and c.status in pending_statuses
                }
            ),
            "collections_this_month_minor": sum(
                c.paid_amount_minor
                for c in matches
                if c.scheduled_date is not None and c.scheduled_date >= month_start
            ),
            "success_rate_percentage": (
                paid_count / len(matches) * 100.0 if matches else 0.0
            ),
        }


def _override(client: TestClient, repository: _FakeCollectionRepository) -> None:
    app = cast(FastAPI, client.app)
    app.dependency_overrides[get_collection_repository] = lambda: repository


def _clear(client: TestClient) -> None:
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_create_collection_persists_document(client: TestClient, settings: Settings) -> None:
    repository = _FakeCollectionRepository()
    _override(client, repository)

    response = client.post(
        "/api/v1/collections",
        headers=_bearer_header(settings),
        json=_collection_payload(),
    )

    assert response.status_code == HTTPStatus.CREATED
    stored = repository.collections[COLLECTION_ID]
    assert stored.business_id == BUSINESS_ID
    assert stored.customer_id == CUSTOMER_ID
    assert stored.status == "paid"
    assert stored.paid_amount_minor == PAID_AMOUNT_MINOR
    assert stored.scheduled_date == date(2026, 7, 28)
    # Per-sync-job metadata must not pollute the stored document.
    assert "idempotencyKey" not in stored.payload
    _clear(client)


def test_create_collection_retry_is_idempotent(client: TestClient, settings: Settings) -> None:
    repository = _FakeCollectionRepository()
    _override(client, repository)

    for _ in range(2):
        response = client.post(
            "/api/v1/collections",
            headers=_bearer_header(settings),
            json=_collection_payload(),
        )
        assert response.status_code == HTTPStatus.CREATED

    assert len(repository.collections) == 1
    _clear(client)


def test_list_collections_filters_by_customer(client: TestClient, settings: Settings) -> None:
    repository = _FakeCollectionRepository()
    _override(client, repository)
    client.post(
        "/api/v1/collections",
        headers=_bearer_header(settings),
        json=_collection_payload(),
    )

    match = client.get(
        f"/api/v1/collections?customer_id={CUSTOMER_ID}",
        headers=_bearer_header(settings),
    )
    assert match.json()["data"]["total"] == 1

    no_match = client.get(
        f"/api/v1/collections?customer_id={uuid4()}",
        headers=_bearer_header(settings),
    )
    assert no_match.json()["data"]["total"] == 0
    _clear(client)


def test_record_payment_upserts_collection_amounts(client: TestClient, settings: Settings) -> None:
    repository = _FakeCollectionRepository()
    _override(client, repository)
    client.post(
        "/api/v1/collections",
        headers=_bearer_header(settings),
        json=_collection_payload(status="pending", paidAmountMinor=0),
    )

    response = client.post(
        f"/api/v1/collections/{COLLECTION_ID}/payments",
        headers=_bearer_header(settings),
        json=_collection_payload(status="paid", paidAmountMinor=PAID_AMOUNT_MINOR),
    )

    assert response.status_code == HTTPStatus.CREATED
    stored = repository.collections[COLLECTION_ID]
    assert stored.status == "paid"
    assert stored.paid_amount_minor == PAID_AMOUNT_MINOR
    _clear(client)


def test_delete_collection_soft_deletes(client: TestClient, settings: Settings) -> None:
    repository = _FakeCollectionRepository()
    _override(client, repository)
    client.post(
        "/api/v1/collections",
        headers=_bearer_header(settings),
        json=_collection_payload(),
    )

    delete_response = client.delete(
        f"/api/v1/collections/{COLLECTION_ID}", headers=_bearer_header(settings)
    )
    assert delete_response.status_code == HTTPStatus.NO_CONTENT
    assert repository.collections[COLLECTION_ID].deleted_at is not None

    list_response = client.get("/api/v1/collections", headers=_bearer_header(settings))
    assert list_response.json()["data"]["total"] == 0
    _clear(client)


def test_collections_require_authentication(client: TestClient) -> None:
    response = client.get("/api/v1/collections")
    assert response.status_code == HTTPStatus.UNAUTHORIZED
