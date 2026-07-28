"""Add customers, loans, and collections tables with real persistence.

Revision ID: 20260728_0003
Revises: 20260727_0002
Create Date: 2026-07-28

These tables back the offline-first mobile sync: the app generates entity
UUIDs client-side and upserts the full camelCase document (kept verbatim in
the ``payload`` JSONB column) alongside flat columns used for querying and
dashboard aggregates. Upsert-by-client-id makes sync retries idempotent.
"""

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "20260728_0003"
down_revision: str | None = "20260727_0002"
branch_labels: str | None = None
depends_on: str | None = None


def upgrade() -> None:
    op.create_table(
        "customers",
        sa.Column("id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("business_id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("customer_code", sa.String(length=50), nullable=False, server_default=""),
        sa.Column("full_name", sa.String(length=200), nullable=False),
        sa.Column("mobile_number", sa.String(length=20), nullable=False, server_default=""),
        sa.Column("status", sa.String(length=20), nullable=False, server_default="active"),
        sa.Column(
            "outstanding_amount_minor",
            sa.Integer(),
            nullable=False,
            server_default="0",
        ),
        sa.Column(
            "payload",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=False,
            server_default="{}",
        ),
        sa.Column("deleted_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.PrimaryKeyConstraint("id", name="pk_customers"),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name="fk_customers_business_id_businesses",
        ),
    )
    op.create_index("ix_customers_business_id", "customers", ["business_id"])
    op.create_index("ix_customers_mobile_number", "customers", ["mobile_number"])

    op.create_table(
        "loans",
        sa.Column("id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("business_id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("customer_id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("loan_amount_minor", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("interest_type", sa.String(length=20), nullable=False, server_default="none"),
        sa.Column(
            "interest_rate_basis_points",
            sa.Integer(),
            nullable=False,
            server_default="0",
        ),
        sa.Column("start_date", sa.Date(), nullable=True),
        sa.Column("end_date", sa.Date(), nullable=True),
        sa.Column(
            "collection_type", sa.String(length=20), nullable=False, server_default="daily"
        ),
        sa.Column(
            "collection_amount_minor",
            sa.Integer(),
            nullable=False,
            server_default="0",
        ),
        sa.Column(
            "outstanding_amount_minor",
            sa.Integer(),
            nullable=False,
            server_default="0",
        ),
        sa.Column("total_paid_minor", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("balance_minor", sa.Integer(), nullable=False, server_default="0"),
        sa.Column(
            "payload",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=False,
            server_default="{}",
        ),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.PrimaryKeyConstraint("id", name="pk_loans"),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name="fk_loans_business_id_businesses",
        ),
        sa.ForeignKeyConstraint(
            ["customer_id"],
            ["customers.id"],
            name="fk_loans_customer_id_customers",
        ),
        sa.UniqueConstraint("customer_id", name="uq_loans_customer_id"),
    )
    op.create_index("ix_loans_business_id", "loans", ["business_id"])
    op.create_index("ix_loans_customer_id", "loans", ["customer_id"])

    op.create_table(
        "collections",
        sa.Column("id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("business_id", sa.Uuid(as_uuid=True), nullable=False),
        sa.Column("customer_id", sa.Uuid(as_uuid=True), nullable=True),
        sa.Column("collector_id", sa.Uuid(as_uuid=True), nullable=True),
        sa.Column("collection_code", sa.String(length=50), nullable=False, server_default=""),
        sa.Column("status", sa.String(length=20), nullable=False, server_default="pending"),
        sa.Column(
            "payment_method", sa.String(length=20), nullable=False, server_default="cash"
        ),
        sa.Column("due_amount_minor", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("paid_amount_minor", sa.Integer(), nullable=False, server_default="0"),
        sa.Column(
            "remaining_amount_minor", sa.Integer(), nullable=False, server_default="0"
        ),
        sa.Column("scheduled_date", sa.Date(), nullable=True),
        sa.Column("payment_date", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "payload",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=False,
            server_default="{}",
        ),
        sa.Column("deleted_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.PrimaryKeyConstraint("id", name="pk_collections"),
        sa.ForeignKeyConstraint(
            ["business_id"],
            ["businesses.id"],
            name="fk_collections_business_id_businesses",
        ),
    )
    op.create_index("ix_collections_business_id", "collections", ["business_id"])
    op.create_index("ix_collections_customer_id", "collections", ["customer_id"])
    op.create_index("ix_collections_collector_id", "collections", ["collector_id"])


def downgrade() -> None:
    op.drop_index("ix_collections_collector_id", table_name="collections")
    op.drop_index("ix_collections_customer_id", table_name="collections")
    op.drop_index("ix_collections_business_id", table_name="collections")
    op.drop_table("collections")
    op.drop_index("ix_loans_customer_id", table_name="loans")
    op.drop_index("ix_loans_business_id", table_name="loans")
    op.drop_table("loans")
    op.drop_index("ix_customers_mobile_number", table_name="customers")
    op.drop_index("ix_customers_business_id", table_name="customers")
    op.drop_table("customers")
