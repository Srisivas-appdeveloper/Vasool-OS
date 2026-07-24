from datetime import UTC, datetime, timedelta
from enum import StrEnum
from typing import Any
from uuid import uuid4

import jwt
from pydantic import BaseModel, ConfigDict, Field, ValidationError

from app.config import Settings
from app.core.errors import AuthenticationError


class TokenType(StrEnum):
    ACCESS = "access"
    REFRESH = "refresh"


class TokenClaims(BaseModel):
    model_config = ConfigDict(extra="forbid")

    sub: str
    token_type: TokenType
    jti: str
    iss: str
    aud: str
    iat: datetime
    exp: datetime
    roles: list[str] = Field(default_factory=list)
    business_id: str | None = None
    device_id: str | None = None


class TokenPair(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"  # noqa: S105 - OAuth token type, not a secret
    access_token_expires_at: datetime
    refresh_token_expires_at: datetime
    business_id: str | None = None


class TokenService:
    def __init__(self, settings: Settings) -> None:
        self._secret = settings.jwt_secret_key.get_secret_value()
        self._algorithm = settings.jwt_algorithm
        self._issuer = settings.jwt_issuer
        self._audience = settings.jwt_audience
        self._leeway_seconds = settings.jwt_leeway_seconds
        self._access_lifetime = timedelta(minutes=settings.access_token_minutes)
        self._refresh_lifetime = timedelta(days=settings.refresh_token_days)

    def create_pair(
        self,
        *,
        subject: str,
        roles: list[str],
        business_id: str | None,
        device_id: str | None,
        now: datetime | None = None,
    ) -> tuple[TokenPair, TokenClaims]:
        issued_at = (now or datetime.now(UTC)).astimezone(UTC)
        access_expiry = issued_at + self._access_lifetime
        refresh_expiry = issued_at + self._refresh_lifetime
        access_claims = self._claims(
            subject=subject,
            token_type=TokenType.ACCESS,
            expires_at=access_expiry,
            issued_at=issued_at,
            roles=roles,
            business_id=business_id,
            device_id=device_id,
        )
        refresh_claims = self._claims(
            subject=subject,
            token_type=TokenType.REFRESH,
            expires_at=refresh_expiry,
            issued_at=issued_at,
            roles=roles,
            business_id=business_id,
            device_id=device_id,
        )
        pair = TokenPair(
            access_token=self._encode(access_claims),
            refresh_token=self._encode(refresh_claims),
            access_token_expires_at=access_expiry,
            refresh_token_expires_at=refresh_expiry,
            business_id=business_id,
        )
        return pair, refresh_claims

    def decode(self, token: str, *, expected_type: TokenType) -> TokenClaims:
        try:
            payload: dict[str, Any] = jwt.decode(
                token,
                self._secret,
                algorithms=[self._algorithm],
                audience=self._audience,
                issuer=self._issuer,
                leeway=self._leeway_seconds,
                options={"require": ["sub", "exp", "iat", "jti", "token_type"]},
            )
            claims = TokenClaims.model_validate(payload)
        except (jwt.PyJWTError, ValidationError) as exc:
            raise AuthenticationError("The token is invalid or expired.") from exc
        if claims.token_type is not expected_type:
            raise AuthenticationError("The token type is not accepted here.")
        return claims

    def _claims(
        self,
        *,
        subject: str,
        token_type: TokenType,
        expires_at: datetime,
        issued_at: datetime,
        roles: list[str],
        business_id: str | None,
        device_id: str | None,
    ) -> TokenClaims:
        return TokenClaims(
            sub=subject,
            token_type=token_type,
            jti=str(uuid4()),
            iss=self._issuer,
            aud=self._audience,
            iat=issued_at,
            exp=expires_at,
            roles=roles,
            business_id=business_id,
            device_id=device_id,
        )

    def _encode(self, claims: TokenClaims) -> str:
        return jwt.encode(
            claims.model_dump(mode="python"),
            self._secret,
            algorithm=self._algorithm,
        )
