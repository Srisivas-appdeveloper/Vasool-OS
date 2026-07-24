from dataclasses import dataclass
from secrets import compare_digest

from app.config import Settings
from app.core.errors import AuthenticationError
from app.security.jwt import TokenClaims, TokenPair, TokenService, TokenType
from app.security.passwords import PasswordHasher
from app.services.refresh_tokens import RefreshTokenStore


@dataclass(frozen=True, slots=True)
class AuthenticatedUser:
    id: str
    display_name: str
    business_id: str
    email: str
    roles: tuple[str, ...]


class AuthenticationService:
    def __init__(
        self,
        token_service: TokenService,
        refresh_tokens: RefreshTokenStore,
        settings: Settings,
        password_hasher: PasswordHasher,
    ) -> None:
        self._token_service = token_service
        self._refresh_tokens = refresh_tokens
        self._settings = settings
        self._password_hasher = password_hasher

    async def login(
        self,
        *,
        identifier: str,
        password: str,
        device_id: str,
    ) -> tuple[AuthenticatedUser, TokenPair]:
        settings = self._settings
        configured_identifier = settings.development_login_identifier.casefold()
        password_hash = settings.development_login_password_hash.get_secret_value()
        identifier_matches = compare_digest(identifier.casefold(), configured_identifier)
        password_matches = settings.development_login_enabled and self._password_hasher.verify(
            password, password_hash
        )
        if not identifier_matches or not password_matches:
            raise AuthenticationError("The identifier or password is incorrect.")

        user = AuthenticatedUser(
            id=str(settings.development_login_user_id),
            display_name=settings.development_login_display_name,
            business_id=str(settings.development_login_business_id),
            email=settings.development_login_identifier,
            roles=("owner",),
        )
        pair = await self.issue_tokens(
            subject=user.id,
            roles=list(user.roles),
            business_id=user.business_id,
            device_id=device_id,
        )
        return user, pair

    async def issue_tokens(
        self,
        *,
        subject: str,
        roles: list[str],
        business_id: str | None,
        device_id: str | None,
    ) -> TokenPair:
        pair, refresh_claims = self._token_service.create_pair(
            subject=subject,
            roles=roles,
            business_id=business_id,
            device_id=device_id,
        )
        await self._register(refresh_claims)
        return pair

    async def refresh(self, refresh_token: str, *, device_id: str | None = None) -> TokenPair:
        claims = self._token_service.decode(
            refresh_token,
            expected_type=TokenType.REFRESH,
        )
        if device_id is not None and claims.device_id != device_id:
            raise AuthenticationError("The refresh token is not valid for this device.")
        if not await self._refresh_tokens.consume(jti=claims.jti):
            raise AuthenticationError("The refresh token was revoked or already used.")
        return await self.issue_tokens(
            subject=claims.sub,
            roles=claims.roles,
            business_id=claims.business_id,
            device_id=claims.device_id,
        )

    async def logout(self, refresh_token: str, *, device_id: str | None = None) -> None:
        claims = self._token_service.decode(
            refresh_token,
            expected_type=TokenType.REFRESH,
        )
        if device_id is not None and claims.device_id != device_id:
            raise AuthenticationError("The refresh token is not valid for this device.")
        await self._refresh_tokens.revoke(jti=claims.jti)

    async def _register(self, claims: TokenClaims) -> None:
        await self._refresh_tokens.register(
            jti=claims.jti,
            subject=claims.sub,
            device_id=claims.device_id,
            expires_at=claims.exp,
        )
