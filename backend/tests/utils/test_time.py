from datetime import UTC

from app.utils.time import utc_now


def test_utc_now_is_timezone_aware() -> None:
    assert utc_now().tzinfo is UTC
