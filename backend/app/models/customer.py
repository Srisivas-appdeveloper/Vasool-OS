from __future__ import annotations

from datetime import date, datetime
from typing import Any
from uuid import UUID

from sqlalchemy import Date, DateTime, ForeignKey, Integer, String, Uuid
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.database.base import Base, TimestampMixin

CUSTOMER_STATUSES = ("active", "inactive", "archived")
INTEREST_TYPES = ("flat", "reducingBalance", "none")
COLLECTION_TYPES = ("daily", "weekly", "monthly", "custom")


class Customer(Base, TimestampMixin):
    """A borrower owned by a business.

    The mobile app is offline-first and generates the entity UUID client-side,
    so the primary key is the client-supplied id (upserted on sync — retries
    are therefore idempotent). The full camelCase document the app uploaded is
    preserved verbatim in ``payload`` so a reinstall can download exactly what
    was originally saved; the flat columns exist only for querying/reporting.
    """

    __tablename__ = "customers"

    id: Mapped[UUID] = mapped_column(Uuid(as_uuid=True), primary_key=True)
    business_id: Mapped[UUID] = mapped_column(ForeignKey("businesses.id"), index=True)
    customer_code: Mapped[str] = mapped_column(String(50), default="")
    full_name: Mapped[str] = mapped_column(String(200))
    mobile_number: Mapped[str] = mapped_column(String(20), index=True, default="")
    status: Mapped[str] = mapped_column(String(20), default="active")
    outstanding_amount_minor: Mapped[int] = mapped_column(Integer, default=0)
    payload: Mapped[dict[str, Any]] = mapped_column(JSONB, default=dict)
    deleted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    deleted_by: Mapped[UUID | None] = mapped_column(
        ForeignKey("users.id"), nullable=True
    )


class Loan(Base, TimestampMixin):
    """The loan embedded in a customer, extracted for querying/reporting.

    The mobile domain model has exactly one loan per customer, so
    ``customer_id`` is unique and the row is upserted every time the parent
    customer syncs. Like customers, the raw embedded document is kept in
    ``payload`` for a lossless round-trip.
    """

    __tablename__ = "loans"

    id: Mapped[UUID] = mapped_column(Uuid(as_uuid=True), primary_key=True)
    business_id: Mapped[UUID] = mapped_column(ForeignKey("businesses.id"), index=True)
    customer_id: Mapped[UUID] = mapped_column(ForeignKey("customers.id"), unique=True, index=True)
    loan_amount_minor: Mapped[int] = mapped_column(Integer, default=0)
    interest_type: Mapped[str] = mapped_column(String(20), default="none")
    interest_rate_basis_points: Mapped[int] = mapped_column(Integer, default=0)
    start_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    end_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    collection_type: Mapped[str] = mapped_column(String(20), default="daily")
    collection_amount_minor: Mapped[int] = mapped_column(Integer, default=0)
    outstanding_amount_minor: Mapped[int] = mapped_column(Integer, default=0)
    total_paid_minor: Mapped[int] = mapped_column(Integer, default=0)
    balance_minor: Mapped[int] = mapped_column(Integer, default=0)
    payload: Mapped[dict[str, Any]] = mapped_column(JSONB, default=dict)
