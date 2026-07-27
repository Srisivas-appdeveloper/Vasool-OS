from enum import StrEnum
from functools import lru_cache
from typing import Literal, Self
from uuid import UUID

from pydantic import AnyHttpUrl, Field, SecretStr, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Environment(StrEnum):
    LOCAL = "local"
    TEST = "test"
    STAGING = "staging"
    PRODUCTION = "production"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    app_name: str = "Vasool OS API"
    app_version: str = "0.1.0"
    environment: Environment = Environment.LOCAL
    debug: bool = False
    api_v1_prefix: str = "/api/v1"
    docs_enabled: bool = True

    database_url: str = "postgresql+asyncpg://vasool:vasool-local@localhost:5432/vasool_os"
    database_pool_size: int = Field(default=10, ge=1, le=100)
    database_max_overflow: int = Field(default=20, ge=0, le=100)
    database_pool_timeout_seconds: int = Field(default=30, ge=1, le=120)

    redis_url: str = "redis://localhost:6379/0"
    redis_key_prefix: str = "vasool-os"

    jwt_secret_key: SecretStr = Field(
        default=SecretStr("local-only-secret-change-before-deployment-32chars"),
        min_length=32,
    )
    jwt_algorithm: Literal["HS256", "HS384", "HS512"] = "HS256"
    access_token_minutes: int = Field(default=15, ge=1, le=60)
    refresh_token_days: int = Field(default=30, ge=1, le=90)
    jwt_leeway_seconds: int = Field(default=30, ge=0, le=300)
    jwt_issuer: str = "vasool-os"
    jwt_audience: str = "vasool-os-mobile"

    development_login_enabled: bool = False
    development_login_identifier: str = "owner@vasool.local"
    development_login_password_hash: SecretStr = SecretStr("")
    development_login_user_id: UUID = UUID("10000000-0000-4000-8000-000000000001")
    development_login_business_id: UUID = UUID("20000000-0000-4000-8000-000000000001")
    development_login_display_name: str = "Vasool Owner"

    cors_origins: list[AnyHttpUrl] = Field(default_factory=list)
    trusted_hosts: list[str] = Field(default_factory=lambda: ["localhost", "127.0.0.1", "10.0.2.2", "api"])
    secure_headers_enabled: bool = True
    rate_limit_enabled: bool = True
    rate_limit_requests: int = Field(default=120, ge=1)
    rate_limit_window_seconds: int = Field(default=60, ge=1)

    log_level: str = "INFO"
    log_json: bool = True

    @property
    def is_production(self) -> bool:
        return self.environment is Environment.PRODUCTION

    @model_validator(mode="after")
    def validate_production_security(self) -> Self:
        if self.development_login_enabled:
            if self.environment not in {Environment.LOCAL, Environment.TEST}:
                raise ValueError(
                    "Development login is permitted only in local and test environments."
                )
            password_hash = self.development_login_password_hash.get_secret_value()
            if not password_hash.startswith("$2"):
                raise ValueError(
                    "Development login requires a bcrypt DEVELOPMENT_LOGIN_PASSWORD_HASH."
                )
        if not self.is_production:
            return self
        secret = self.jwt_secret_key.get_secret_value()
        if "local-only" in secret or "replace-with" in secret:
            raise ValueError("Production requires a unique JWT_SECRET_KEY.")
        if self.debug:
            raise ValueError("DEBUG must be false in production.")
        if not self.database_url.startswith("postgresql+asyncpg://"):
            raise ValueError("Production requires async PostgreSQL.")
        if "vasool-local" in self.database_url or "replace-" in self.database_url:
            raise ValueError("Production requires unique database credentials.")
        if not self.trusted_hosts or "*" in self.trusted_hosts:
            raise ValueError("Production requires explicit TRUSTED_HOSTS.")
        return self


@lru_cache
def get_settings() -> Settings:
    return Settings()
