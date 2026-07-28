"""SQLAlchemy models.

Import model modules here so Alembic autogenerate can discover them via
`Base.metadata`.
"""

from app.models.business import Business
from app.models.collection import Collection
from app.models.customer import Customer, Loan
from app.models.user import User

__all__ = ["Business", "Collection", "Customer", "Loan", "User"]
