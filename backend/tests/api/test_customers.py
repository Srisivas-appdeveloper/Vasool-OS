from datetime import UTC, datetime
from http import HTTPStatus
from typing import cast
from uuid import UUID, uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.config import Settings
from app.dependencies.services import (
    get_audit_log_repository,
    get_collection_repository,
    get_customer_repository,
    get_loan_repository,
    get_sync_log_repository,
)
from app.models.audit_log import AuditLog
from app.models.customer import Customer, Loan
from app.security.jwt import TokenService

BUSINESS_ID = uuid4()
CUSTOMER_ID = uuid4()
LOAN_AMOUNT_MINOR = 1000000


def _bearer_header(settings: Settings, *, roles: list[str] | None = None) -> dict[str, str]:
    pair, _ = TokenService(settings).create_pair(
        subject=str(uuid4()),
        roles=roles if roles is not None else ["superAdmin"],
        business_id=str(BUSINESS_ID),
        device_id="device-1",
    )
    return {"Authorization": f"Bearer {pair.access_token}"}


def _customer_payload(**overrides: object) -> dict[str, object]:
    payload: dict[str, object] = {
        "id": str(CUSTOMER_ID),
        "customerCode": "CUST-0001",
        "fullName": "Ramesh Kumar",
        "mobileNumber": "9876543210",
        "address": "12 Bazaar St",
        "city": "Madurai",
        "state": "TN",
        "pinCode": "625001",
        "status": "active",
        "notes": "",
        "loan": {
            "loanAmountMinor": LOAN_AMOUNT_MINOR,
            "interestType": "flat",
            "interestRateBasisPoints": 1200,
            "startDate": "2026-07-01T00:00:00.000Z",
            "endDate": "2026-12-01T00:00:00.000Z",
            "collectionType": "daily",
            "collectionAmountMinor": 10000,
            "outstandingAmountMinor": LOAN_AMOUNT_MINOR,
            "totalPaidMinor": 0,
            "balanceMinor": LOAN_AMOUNT_MINOR,
        },
        "createdAt": "2026-07-28T10:00:00.000Z",
        "updatedAt": "2026-07-28T10:00:00.000Z",
        "deletedAt": None,
        "collectionLocations": [],
    }
    payload.update(overrides)
    return payload


class _FakeCustomerRepository:
    def __init__(self) -> None:
        self.customers: dict[UUID, Customer] = {}

    async def get_for_business(self, business_id: UUID, customer_id: UUID) -> Customer | None:
        customer = self.customers.get(customer_id)
        if customer is None or customer.business_id != business_id:
            return None
        return customer

    async def list_for_business(
        self,
        business_id: UUID,
        *,
        offset: int = 0,
        limit: int = 100,
        search: str | None = None,
        include_deleted: bool = False,
    ) -> list[Customer]:
        matches = [
            customer
            for customer in self.customers.values()
            if customer.business_id == business_id
            and (include_deleted or customer.deleted_at is None)
        ]
        if search:
            matches = [
                customer for customer in matches if search.lower() in customer.full_name.lower()
            ]
        return matches[offset : offset + limit]

    async def count_for_business(
        self,
        business_id: UUID,
        *,
        search: str | None = None,
        include_deleted: bool = False,
    ) -> int:
        return len(
            await self.list_for_business(
                business_id,
                search=search,
                include_deleted=include_deleted,
                limit=100000,
            )
        )

    async def save(self, customer: Customer) -> Customer:
        now = datetime.now(UTC)
        if customer.created_at is None:
            customer.created_at = now
        customer.updated_at = now
        self.customers[customer.id] = customer
        return customer

    async def delete(self, customer: Customer) -> None:
        self.customers.pop(customer.id, None)

    async def count_active_for_business(self, business_id: UUID) -> int:
        return len(
            [
                customer
                for customer in self.customers.values()
                if customer.business_id == business_id
                and customer.deleted_at is None
                and customer.status == "active"
            ]
        )


class _FakeLoanRepository:
    def __init__(self) -> None:
        self.loans: dict[UUID, Loan] = {}

    async def get(self, identifier: UUID) -> Loan | None:
        return self.loans.get(identifier)

    async def get_for_customer(self, business_id: UUID, customer_id: UUID) -> Loan | None:
        for loan in self.loans.values():
            if loan.business_id == business_id and loan.customer_id == customer_id:
                return loan
        return None

    async def list_for_business(
        self, business_id: UUID, *, offset: int = 0, limit: int = 100
    ) -> list[Loan]:
        matches = [loan for loan in self.loans.values() if loan.business_id == business_id]
        return matches[offset : offset + limit]

    async def save_for_customer(self, loan: Loan) -> Loan:
        existing = await self.get_for_customer(loan.business_id, loan.customer_id)
        if existing is not None:
            loan.id = existing.id
        now = datetime.now(UTC)
        if loan.created_at is None:
            loan.created_at = now
        loan.updated_at = now
        self.loans[loan.id] = loan
        return loan

    async def delete_for_customer(self, business_id: UUID, customer_id: UUID) -> int:
        loan = await self.get_for_customer(business_id, customer_id)
        if loan is None:
            return 0
        del self.loans[loan.id]
        return 1

    async def summary_for_business(self, business_id: UUID) -> dict[str, int]:
        matches = [loan for loan in self.loans.values() if loan.business_id == business_id]
        active = len([loan for loan in matches if loan.outstanding_amount_minor > 0])
        return {
            "outstanding_amount_minor": sum(loan.outstanding_amount_minor for loan in matches),
            "active_loans_count": active,
            "completed_loans_count": len(matches) - active,
        }


class _FakeCollectionRepository:
    def __init__(self, *, pending_count: int = 0) -> None:
        self.pending_count = pending_count
        self.collection_ids_for_customer: dict[UUID, list[UUID]] = {}

    async def count_for_business(self, business_id: UUID, **_: object) -> int:
        return self.pending_count

    async def delete_for_customer(self, business_id: UUID, customer_id: UUID) -> list[UUID]:
        return self.collection_ids_for_customer.pop(customer_id, [])


class _FakeAuditLogRepository:
    def __init__(self) -> None:
        self.records: list[AuditLog] = []

    async def record(
        self,
        *,
        business_id: UUID,
        actor_user_id: UUID | None,
        action: str,
        entity_type: str,
        entity_id: UUID,
        details: dict[str, object] | None = None,
    ) -> AuditLog:
        entry = AuditLog(
            business_id=business_id,
            actor_user_id=actor_user_id,
            action=action,
            entity_type=entity_type,
            entity_id=entity_id,
            details=details,
        )
        self.records.append(entry)
        return entry


class _FakeSyncLogRepository:
    def __init__(self) -> None:
        self.deleted_calls: list[tuple[str, list[str]]] = []

    async def delete_for_entities(
        self, business_id: UUID, entity_type: str, entity_ids: list[str]
    ) -> int:
        self.deleted_calls.append((entity_type, list(entity_ids)))
        return len(entity_ids)


def _override(
    client: TestClient,
    customers: _FakeCustomerRepository,
    *,
    loans: _FakeLoanRepository | None = None,
    collections: _FakeCollectionRepository | None = None,
    audit_logs: _FakeAuditLogRepository | None = None,
    sync_logs: _FakeSyncLogRepository | None = None,
) -> None:
    app = cast(FastAPI, client.app)
    app.dependency_overrides[get_customer_repository] = lambda: customers
    if loans is not None:
        app.dependency_overrides[get_loan_repository] = lambda: loans
    if collections is not None:
        app.dependency_overrides[get_collection_repository] = lambda: collections
    if audit_logs is not None:
        app.dependency_overrides[get_audit_log_repository] = lambda: audit_logs
    if sync_logs is not None:
        app.dependency_overrides[get_sync_log_repository] = lambda: sync_logs


def _clear(client: TestClient) -> None:
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_create_customer_persists_document_and_embedded_loan(
    client: TestClient, settings: Settings
) -> None:
    customers = _FakeCustomerRepository()
    loans = _FakeLoanRepository()
    _override(
        client,
        customers,
        loans=loans,
    )

    response = client.post(
        "/api/v1/customers",
        headers=_bearer_header(settings),
        json=_customer_payload(),
    )

    assert response.status_code == HTTPStatus.CREATED
    assert response.json()["data"]["fullName"] == "Ramesh Kumar"
    stored = customers.customers[CUSTOMER_ID]
    assert stored.business_id == BUSINESS_ID
    assert stored.full_name == "Ramesh Kumar"
    assert stored.mobile_number == "9876543210"
    assert stored.outstanding_amount_minor == LOAN_AMOUNT_MINOR
    assert stored.payload["loan"]["loanAmountMinor"] == LOAN_AMOUNT_MINOR
    stored_loans = list(loans.loans.values())
    assert len(stored_loans) == 1
    assert stored_loans[0].customer_id == CUSTOMER_ID
    assert stored_loans[0].collection_type == "daily"
    _clear(client)


def test_create_customer_retry_is_idempotent(client: TestClient, settings: Settings) -> None:
    customers = _FakeCustomerRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
    )

    for _ in range(2):
        response = client.post(
            "/api/v1/customers",
            headers=_bearer_header(settings),
            json=_customer_payload(),
        )
        assert response.status_code == HTTPStatus.CREATED

    assert len(customers.customers) == 1
    _clear(client)


def test_create_customer_rejects_missing_id(client: TestClient, settings: Settings) -> None:
    _override(
        client,
        _FakeCustomerRepository(),
        loans=_FakeLoanRepository(),
    )
    payload = _customer_payload()
    payload.pop("id")

    response = client.post("/api/v1/customers", headers=_bearer_header(settings), json=payload)

    assert response.status_code == HTTPStatus.UNPROCESSABLE_ENTITY
    assert "id" in response.json()["error"]["message"]
    _clear(client)


def test_create_customer_rejects_missing_full_name(client: TestClient, settings: Settings) -> None:
    _override(
        client,
        _FakeCustomerRepository(),
        loans=_FakeLoanRepository(),
    )

    response = client.post(
        "/api/v1/customers",
        headers=_bearer_header(settings),
        json=_customer_payload(fullName="  "),
    )

    assert response.status_code == HTTPStatus.UNPROCESSABLE_ENTITY
    assert "fullName" in response.json()["error"]["message"]
    _clear(client)


def test_list_customers_returns_stored_documents(client: TestClient, settings: Settings) -> None:
    customers = _FakeCustomerRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
    )
    client.post(
        "/api/v1/customers",
        headers=_bearer_header(settings),
        json=_customer_payload(),
    )

    response = client.get("/api/v1/customers", headers=_bearer_header(settings))

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["total"] == 1
    assert data["items"][0]["id"] == str(CUSTOMER_ID)
    assert data["items"][0]["loan"]["collectionType"] == "daily"
    _clear(client)


def test_get_customer_returns_404_for_unknown_id(client: TestClient, settings: Settings) -> None:
    _override(
        client,
        _FakeCustomerRepository(),
        loans=_FakeLoanRepository(),
    )

    response = client.get(f"/api/v1/customers/{uuid4()}", headers=_bearer_header(settings))

    assert response.status_code == HTTPStatus.NOT_FOUND
    _clear(client)


def test_update_customer_upserts_by_path_id(client: TestClient, settings: Settings) -> None:
    customers = _FakeCustomerRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
    )

    response = client.put(
        f"/api/v1/customers/{CUSTOMER_ID}",
        headers=_bearer_header(settings),
        json=_customer_payload(fullName="Ramesh K"),
    )

    assert response.status_code == HTTPStatus.OK
    assert customers.customers[CUSTOMER_ID].full_name == "Ramesh K"
    _clear(client)


def test_delete_customer_soft_deletes_and_hides_from_list(
    client: TestClient, settings: Settings
) -> None:
    customers = _FakeCustomerRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
        collections=_FakeCollectionRepository(pending_count=0),
    )
    client.post(
        "/api/v1/customers",
        headers=_bearer_header(settings),
        json=_customer_payload(
            loan={
                "loanAmountMinor": LOAN_AMOUNT_MINOR,
                "interestType": "flat",
                "interestRateBasisPoints": 1200,
                "startDate": "2026-07-01T00:00:00.000Z",
                "endDate": "2026-12-01T00:00:00.000Z",
                "collectionType": "daily",
                "collectionAmountMinor": 10000,
                "outstandingAmountMinor": 0,
                "totalPaidMinor": LOAN_AMOUNT_MINOR,
                "balanceMinor": 0,
            },
        ),
    )

    delete_response = client.delete(
        f"/api/v1/customers/{CUSTOMER_ID}", headers=_bearer_header(settings)
    )
    assert delete_response.status_code == HTTPStatus.NO_CONTENT
    assert customers.customers[CUSTOMER_ID].deleted_at is not None
    assert customers.customers[CUSTOMER_ID].payload["deletedAt"] is not None

    list_response = client.get("/api/v1/customers", headers=_bearer_header(settings))
    assert list_response.json()["data"]["total"] == 0
    _clear(client)


def test_delete_customer_blocked_when_outstanding_balance_exists(
    client: TestClient, settings: Settings
) -> None:
    """A customer with money still owed must not be deletable, and the sync
    queue must be able to tell the rejection apart from a transient failure:
    this must come back as a real 400 with a stable error code, never a
    crash. The delete endpoint used to pass an invalid `code=` keyword to
    `ApplicationError`, which raised `TypeError` and surfaced as a generic
    500 — mobile classified that 500 as transient and retried it forever
    with no way to ever succeed, since the underlying rejection reason never
    changes."""
    customers = _FakeCustomerRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
        collections=_FakeCollectionRepository(pending_count=0),
    )
    client.post(
        "/api/v1/customers",
        headers=_bearer_header(settings),
        json=_customer_payload(),
    )

    delete_response = client.delete(
        f"/api/v1/customers/{CUSTOMER_ID}", headers=_bearer_header(settings)
    )

    assert delete_response.status_code == HTTPStatus.BAD_REQUEST
    body = delete_response.json()
    assert body["error"]["code"] == "CUSTOMER_HAS_COLLECTIONS"
    assert customers.customers[CUSTOMER_ID].deleted_at is None
    _clear(client)


def test_archive_customer_succeeds_even_with_collections(
    client: TestClient, settings: Settings
) -> None:
    customers = _FakeCustomerRepository()
    audit_logs = _FakeAuditLogRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
        collections=_FakeCollectionRepository(pending_count=3),
        audit_logs=audit_logs,
        sync_logs=_FakeSyncLogRepository(),
    )
    client.post("/api/v1/customers", headers=_bearer_header(settings), json=_customer_payload())

    response = client.delete(
        f"/api/v1/customers/{CUSTOMER_ID}?mode=archive", headers=_bearer_header(settings)
    )

    assert response.status_code == HTTPStatus.NO_CONTENT
    stored = customers.customers[CUSTOMER_ID]
    assert stored.status == "archived"
    assert stored.deleted_at is not None
    assert stored.deleted_by is not None
    assert stored.payload["status"] == "archived"
    assert [record.action for record in audit_logs.records] == ["customer.archived"]
    assert audit_logs.records[0].entity_id == CUSTOMER_ID
    _clear(client)


def test_cascade_delete_removes_customer_loan_collections_and_records_audit(
    client: TestClient, settings: Settings
) -> None:
    customers = _FakeCustomerRepository()
    loans = _FakeLoanRepository()
    collections = _FakeCollectionRepository()
    audit_logs = _FakeAuditLogRepository()
    sync_logs = _FakeSyncLogRepository()
    _override(
        client,
        customers,
        loans=loans,
        collections=collections,
        audit_logs=audit_logs,
        sync_logs=sync_logs,
    )
    client.post("/api/v1/customers", headers=_bearer_header(settings), json=_customer_payload())
    collection_ids = [uuid4(), uuid4()]
    collections.collection_ids_for_customer[CUSTOMER_ID] = collection_ids

    response = client.delete(
        f"/api/v1/customers/{CUSTOMER_ID}?mode=cascade",
        headers=_bearer_header(settings, roles=["superAdmin"]),
    )

    assert response.status_code == HTTPStatus.NO_CONTENT
    assert CUSTOMER_ID not in customers.customers
    assert len(loans.loans) == 0
    assert [record.action for record in audit_logs.records] == ["customer.cascade_deleted"]
    audit_details = audit_logs.records[0].details
    assert audit_details == {"collections_deleted": 2, "loans_deleted": 1}
    assert ("customer", [str(CUSTOMER_ID)]) in sync_logs.deleted_calls
    assert ("collection", [str(cid) for cid in collection_ids]) in sync_logs.deleted_calls
    _clear(client)


def test_cascade_delete_requires_super_admin(client: TestClient, settings: Settings) -> None:
    customers = _FakeCustomerRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
        collections=_FakeCollectionRepository(),
        audit_logs=_FakeAuditLogRepository(),
        sync_logs=_FakeSyncLogRepository(),
    )
    client.post("/api/v1/customers", headers=_bearer_header(settings), json=_customer_payload())

    response = client.delete(
        f"/api/v1/customers/{CUSTOMER_ID}?mode=cascade",
        headers=_bearer_header(settings, roles=["collector"]),
    )

    assert response.status_code == HTTPStatus.FORBIDDEN
    assert CUSTOMER_ID in customers.customers
    _clear(client)


def test_restore_customer_reactivates_archived_customer(
    client: TestClient, settings: Settings
) -> None:
    customers = _FakeCustomerRepository()
    audit_logs = _FakeAuditLogRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
        collections=_FakeCollectionRepository(pending_count=1),
        audit_logs=audit_logs,
        sync_logs=_FakeSyncLogRepository(),
    )
    client.post("/api/v1/customers", headers=_bearer_header(settings), json=_customer_payload())
    client.delete(f"/api/v1/customers/{CUSTOMER_ID}?mode=archive", headers=_bearer_header(settings))

    response = client.put(
        f"/api/v1/customers/{CUSTOMER_ID}/restore", headers=_bearer_header(settings)
    )

    assert response.status_code == HTTPStatus.OK
    stored = customers.customers[CUSTOMER_ID]
    assert stored.status == "active"
    assert stored.deleted_at is None
    assert stored.deleted_by is None
    assert response.json()["data"]["status"] == "active"
    assert [record.action for record in audit_logs.records] == [
        "customer.archived",
        "customer.restored",
    ]
    _clear(client)


def test_restore_customer_rejects_non_archived_customer(
    client: TestClient, settings: Settings
) -> None:
    customers = _FakeCustomerRepository()
    _override(
        client,
        customers,
        loans=_FakeLoanRepository(),
        collections=_FakeCollectionRepository(),
        audit_logs=_FakeAuditLogRepository(),
        sync_logs=_FakeSyncLogRepository(),
    )
    client.post("/api/v1/customers", headers=_bearer_header(settings), json=_customer_payload())

    response = client.put(
        f"/api/v1/customers/{CUSTOMER_ID}/restore", headers=_bearer_header(settings)
    )

    assert response.status_code == HTTPStatus.BAD_REQUEST
    assert response.json()["error"]["code"] == "CUSTOMER_NOT_ARCHIVED"
    _clear(client)


def test_customers_require_authentication(client: TestClient) -> None:
    response = client.get("/api/v1/customers")
    assert response.status_code == HTTPStatus.UNAUTHORIZED
