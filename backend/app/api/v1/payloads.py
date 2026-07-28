"""Helpers for parsing offline-first mobile sync payloads.

The mobile app uploads complete camelCase entity documents with
client-generated UUIDs. These helpers extract typed values tolerantly
(camelCase or snake_case keys, ISO-8601 strings) and raise a 422
``ValidationError`` with the real reason when a required value is missing or
malformed — never a silent default for identity fields.
"""

from datetime import date, datetime
from typing import Any
from uuid import UUID

from app.core.errors import ValidationError


def first(payload: dict[str, Any], *keys: str, default: Any = None) -> Any:
    """Return the first non-None value among camel/snake-case key variants."""
    for key in keys:
        value = payload.get(key)
        if value is not None:
            return value
    return default


def parse_uuid(value: Any, field: str) -> UUID:
    if isinstance(value, UUID):
        return value
    if isinstance(value, str) and value.strip():
        try:
            return UUID(value.strip())
        except ValueError:
            pass
    raise ValidationError(f"'{field}' must be a valid UUID.")


def parse_optional_uuid(value: Any, field: str) -> UUID | None:
    if value is None or (isinstance(value, str) and not value.strip()):
        return None
    return parse_uuid(value, field)


def parse_int(value: Any, field: str, *, default: int = 0) -> int:
    if value is None:
        return default
    if isinstance(value, bool):
        raise ValidationError(f"'{field}' must be an integer.")
    if isinstance(value, (int, float)):
        return int(value)
    if isinstance(value, str) and value.strip():
        try:
            return int(float(value.strip()))
        except ValueError:
            pass
    raise ValidationError(f"'{field}' must be an integer.")


def parse_str(value: Any, *, default: str = "") -> str:
    if value is None:
        return default
    return str(value)


def parse_datetime(value: Any, field: str) -> datetime | None:
    if value is None or (isinstance(value, str) and not value.strip()):
        return None
    if isinstance(value, datetime):
        return value
    if isinstance(value, str):
        try:
            return datetime.fromisoformat(value.strip().replace("Z", "+00:00"))
        except ValueError:
            pass
    raise ValidationError(f"'{field}' must be an ISO-8601 datetime.")


def parse_date(value: Any, field: str) -> date | None:
    if value is None or (isinstance(value, str) and not value.strip()):
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    if isinstance(value, str):
        try:
            return date.fromisoformat(value.strip()[:10])
        except ValueError:
            pass
    raise ValidationError(f"'{field}' must be an ISO-8601 date.")
