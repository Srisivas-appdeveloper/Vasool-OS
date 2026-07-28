from datetime import UTC, date, datetime
from uuid import uuid4

import pytest

from app.api.v1.payloads import (
    first,
    parse_date,
    parse_datetime,
    parse_int,
    parse_optional_uuid,
    parse_str,
    parse_uuid,
)
from app.core.errors import ValidationError

FIVE = 5
FIVE_FLOAT = 5.9
FORTY_TWO = 42
SEVEN = 7


def test_first_returns_first_non_none_variant() -> None:
    payload = {"fullName": "Ramesh", "full_name": "Ignored"}
    assert first(payload, "fullName", "full_name") == "Ramesh"
    assert first(payload, "missing", "also_missing", default="d") == "d"
    assert first({"a": None, "b": 2}, "a", "b") == 2  # noqa: PLR2004


def test_parse_uuid_accepts_uuid_and_string() -> None:
    value = uuid4()
    assert parse_uuid(value, "id") == value
    assert parse_uuid(str(value), "id") == value


def test_parse_uuid_rejects_invalid_values() -> None:
    with pytest.raises(ValidationError):
        parse_uuid("not-a-uuid", "id")
    with pytest.raises(ValidationError):
        parse_uuid(None, "id")
    with pytest.raises(ValidationError):
        parse_uuid("", "id")
    with pytest.raises(ValidationError):
        parse_uuid(123, "id")


def test_parse_optional_uuid() -> None:
    assert parse_optional_uuid(None, "customerId") is None
    assert parse_optional_uuid("", "customerId") is None
    value = uuid4()
    assert parse_optional_uuid(str(value), "customerId") == value


def test_parse_int_coerces_numbers_and_numeric_strings() -> None:
    assert parse_int(FIVE, "x") == FIVE
    assert parse_int(FIVE_FLOAT, "x") == FIVE
    assert parse_int("42", "x") == FORTY_TWO
    assert parse_int(None, "x", default=SEVEN) == SEVEN


def test_parse_int_rejects_non_numbers() -> None:
    with pytest.raises(ValidationError):
        parse_int(True, "x")
    with pytest.raises(ValidationError):
        parse_int("abc", "x")
    with pytest.raises(ValidationError):
        parse_int(object(), "x")


def test_parse_str() -> None:
    assert parse_str(None, default="d") == "d"
    assert parse_str(123) == "123"


def test_parse_datetime_handles_iso_strings_and_objects() -> None:
    moment = datetime(2026, 7, 28, 10, 0, tzinfo=UTC)
    assert parse_datetime(moment, "createdAt") is moment
    assert parse_datetime("2026-07-28T10:00:00+00:00", "createdAt") == moment
    assert parse_datetime("2026-07-28T10:00:00Z", "createdAt") == moment
    assert parse_datetime(None, "createdAt") is None
    assert parse_datetime("", "createdAt") is None


def test_parse_datetime_rejects_garbage() -> None:
    with pytest.raises(ValidationError):
        parse_datetime("28/07/2026", "createdAt")
    with pytest.raises(ValidationError):
        parse_datetime(12345, "createdAt")


def test_parse_date_handles_strings_and_datetimes() -> None:
    assert parse_date("2026-07-28", "scheduledDate") == date(2026, 7, 28)
    assert parse_date("2026-07-28T10:00:00.000Z", "scheduledDate") == date(2026, 7, 28)
    assert parse_date(datetime(2026, 7, 28, 10, 0), "scheduledDate") == date(2026, 7, 28)
    assert parse_date(date(2026, 7, 28), "scheduledDate") == date(2026, 7, 28)
    assert parse_date(None, "scheduledDate") is None


def test_parse_date_rejects_garbage() -> None:
    with pytest.raises(ValidationError):
        parse_date("not-a-date", "scheduledDate")
    with pytest.raises(ValidationError):
        parse_date(20260728, "scheduledDate")
