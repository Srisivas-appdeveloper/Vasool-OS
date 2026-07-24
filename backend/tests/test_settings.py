import pytest
from pydantic import ValidationError

from app.config import Environment, Settings

DEFAULT_ACCESS_TOKEN_MINUTES = 15


def test_local_settings_have_safe_operational_defaults() -> None:
    settings = Settings(_env_file=None)

    assert settings.environment is Environment.LOCAL
    assert settings.debug is False
    assert settings.access_token_minutes == DEFAULT_ACCESS_TOKEN_MINUTES
    assert "*" not in settings.trusted_hosts


def test_production_rejects_local_secret() -> None:
    with pytest.raises(ValidationError, match="unique JWT_SECRET_KEY"):
        Settings(
            _env_file=None,
            environment=Environment.PRODUCTION,
            trusted_hosts=["api.example.com"],
        )


def test_production_rejects_wildcard_hosts() -> None:
    with pytest.raises(ValidationError, match="explicit TRUSTED_HOSTS"):
        Settings(
            _env_file=None,
            environment=Environment.PRODUCTION,
            jwt_secret_key="production-secret-that-is-longer-than-thirty-two-characters",
            trusted_hosts=["*"],
            database_url=("postgresql+asyncpg://vasool:secure-password@db:5432/vasool_os"),
        )


def test_production_requires_async_postgres() -> None:
    with pytest.raises(ValidationError, match="async PostgreSQL"):
        Settings(
            _env_file=None,
            environment=Environment.PRODUCTION,
            jwt_secret_key="production-secret-that-is-longer-than-thirty-two-characters",
            trusted_hosts=["api.example.com"],
            database_url="sqlite+aiosqlite:///test.db",
        )


def test_short_jwt_secret_is_rejected() -> None:
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment=Environment.TEST,
            jwt_secret_key="too-short",
        )


def test_production_rejects_example_credentials() -> None:
    with pytest.raises(ValidationError, match="unique JWT_SECRET_KEY"):
        Settings(
            _env_file=None,
            environment=Environment.PRODUCTION,
            jwt_secret_key="replace-with-a-random-secret-at-least-32-characters",
            trusted_hosts=["api.example.com"],
            database_url=("postgresql+asyncpg://vasool:secure-password@db:5432/vasool_os"),
        )


def test_production_rejects_default_database_credentials() -> None:
    with pytest.raises(ValidationError, match="unique database credentials"):
        Settings(
            _env_file=None,
            environment=Environment.PRODUCTION,
            jwt_secret_key="production-secret-that-is-longer-than-thirty-two-characters",
            trusted_hosts=["api.example.com"],
        )


def test_non_local_environment_rejects_development_login() -> None:
    with pytest.raises(ValidationError, match="only in local and test"):
        Settings(
            _env_file=None,
            environment=Environment.STAGING,
            development_login_enabled=True,
            development_login_password_hash="$2b$12$development-hash-value",
        )


def test_development_login_requires_bcrypt_hash() -> None:
    with pytest.raises(ValidationError, match="requires a bcrypt"):
        Settings(
            _env_file=None,
            environment=Environment.LOCAL,
            development_login_enabled=True,
            development_login_password_hash="plain-text-is-not-accepted",
        )
