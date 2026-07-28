from datetime import UTC, date, datetime
from http import HTTPStatus
from typing import cast
from uuid import UUID, uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.config import Settings
from app.dependencies.services import (
    get_collection_repository,
    get_customer_repository,
    get_loan_repository,
)
from app.models.collection import Collection
from app.models.customer import Customer, Loan
from app.security.jwt import TokenService
from tests.api.test_collections import _FakeCollectionRepository
from tests.api.test_customers import _FakeCustomerRepository, _FakeLoanRepository

BUSINESS_ID = uuid4()
LOAN_AMOUNT_MINOR = 1000000
OUTSTANDING_MINOR = 500000
PAID_AMOUNT_MINOR = 10000
SUCCESS_RATE_FULL = 100.0


def _bearer_header(settings: Settings) -> dict[str, str]:
    pair, _ = TokenService(settings).create_pair(
        subject=str(uuid4()),
        roles=["superAdmin"],
        business_id=str(BUSINESS_ID),
        device_id="device-1",
    )
    return {"Authorization": f"Bearer {pair.access_token}"}


def _make_loan(business_id: UUID, customer_id: UUID, **overrides: object) -> Loan:
    now = datetime.now(UTC)
    defaults: dict[str, object] = {
        "id": uuid4(),
        "business_id": business_id,
        "customer_id": customer_id,
        "loan_amount_minor": LOAN_AMOUNT_MINOR,
        "interest_type": "flat",
        "interest_rate_basis_points": 1200,
        "start_date": date(2026, 7, 1),
        "end_date": date(2026, 12, 1),
        "collection_type": "daily",
        "collection_amount_minor": 10000,
        "outstanding_amount_minor": 1000000,
        "total_paid_minor": 0,
        "balance_minor": 1000000,
        "payload": {"loanAmountMinor": LOAN_AMOUNT_MINOR},
        "created_at": now,
        "updated_at": now,
    }
    defaults.update(overrides)
    return Loan(**defaults)  # type: ignore[arg-type]


def _override_all(
    client: TestClient,
    customers: _FakeCustomerRepository,
    loans: _FakeLoanRepository,
    collections: _FakeCollectionRepository,
) -> None:
    app = cast(FastAPI, client.app)
    app.dependency_overrides[get_customer_repository] = lambda: customers
    app.dependency_overrides[get_loan_repository] = lambda: loans
    app.dependency_overrides[get_collection_repository] = lambda: collections


def _clear(client: TestClient) -> None:
    cast(FastAPI, client.app).dependency_overrides.clear()


def test_list_loans_returns_documents_with_customer_id(
    client: TestClient, settings: Settings
) -> None:
    loans = _FakeLoanRepository()
    loan = _make_loan(BUSINESS_ID, uuid4())
    loans.loans[loan.id] = loan
    _override_all(client, _FakeCustomerRepository(), loans, _FakeCollectionRepository())

    response = client.get("/api/v1/loans", headers=_bearer_header(settings))

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["total"] == 1
    assert data["items"][0]["customerId"] == str(loan.customer_id)
    assert data["items"][0]["loanAmountMinor"] == LOAN_AMOUNT_MINOR
    _clear(client)


def test_get_loan_scopes_to_business(client: TestClient, settings: Settings) -> None:
    loans = _FakeLoanRepository()
    foreign_loan = _make_loan(uuid4(), uuid4())
    loans.loans[foreign_loan.id] = foreign_loan
    _override_all(client, _FakeCustomerRepository(), loans, _FakeCollectionRepository())

    response = client.get(f"/api/v1/loans/{foreign_loan.id}", headers=_bearer_header(settings))

    assert response.status_code == HTTPStatus.NOT_FOUND
    _clear(client)


def test_dashboard_summary_computes_from_stored_data(
    client: TestClient, settings: Settings
) -> None:
    customers = _FakeCustomerRepository()
    loans = _FakeLoanRepository()
    collections = _FakeCollectionRepository()

    now = datetime.now(UTC)
    customer = Customer(
        id=uuid4(),
        business_id=BUSINESS_ID,
        customer_code="C1",
        full_name="Ramesh",
        mobile_number="9000000001",
        status="active",
        outstanding_amount_minor=OUTSTANDING_MINOR,
        payload={"fullName": "Ramesh"},
        created_at=now,
        updated_at=now,
    )
    customers.customers[customer.id] = customer

    loan = _make_loan(BUSINESS_ID, customer.id, outstanding_amount_minor=OUTSTANDING_MINOR)
    loans.loans[loan.id] = loan

    today = date.today()
    collection = Collection(
        id=uuid4(),
        business_id=BUSINESS_ID,
        customer_id=customer.id,
        collector_id=None,
        collection_code="COL-1",
        status="paid",
        payment_method="cash",
        due_amount_minor=PAID_AMOUNT_MINOR,
        paid_amount_minor=PAID_AMOUNT_MINOR,
        remaining_amount_minor=0,
        scheduled_date=today,
        payment_date=now,
        payload={},
        created_at=now,
        updated_at=now,
    )
    collections.collections[collection.id] = collection

    _override_all(client, customers, loans, collections)

    response = client.get("/api/v1/dashboard/summary", headers=_bearer_header(settings))

    assert response.status_code == HTTPStatus.OK
    data = response.json()["data"]
    assert data["total_active_customers"] == 1
    assert data["outstanding_amount_minor"] == OUTSTANDING_MINOR
    assert data["today_collected_minor"] == PAID_AMOUNT_MINOR
    assert data["collections_this_month_minor"] == PAID_AMOUNT_MINOR
    assert data["success_rate_percentage"] == SUCCESS_RATE_FULL
    assert data["active_loans_count"] == 1
    assert data["completed_loans_count"] == 0
    _clear(client)


def test_dashboard_activity_returns_recent_events(client: TestClient, settings: Settings) -> None:
    customers = _FakeCustomerRepository()
    now = datetime.now(UTC)
    customer = Customer(
        id=uuid4(),
        business_id=BUSINESS_ID,
        customer_code="C1",
        full_name="Ramesh",
        mobile_number="9000000001",
        status="active",
        outstanding_amount_minor=0,
        payload={"fullName": "Ramesh"},
        created_at=now,
        updated_at=now,
    )
    customers.customers[customer.id] = customer
    _override_all(client, customers, _FakeLoanRepository(), _FakeCollectionRepository())

    response = client.get("/api/v1/dashboard/activity", headers=_bearer_header(settings))

    assert response.status_code == HTTPStatus.OK
    items = response.json()["data"]
    assert len(items) == 1
    assert items[0]["type"] == "customer"
    assert items[0]["description"] == "Ramesh"
    _clear(client)
