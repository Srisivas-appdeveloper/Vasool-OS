from app.core.errors import AuthenticationError
from app.security.jwt import TokenClaims, TokenPair, TokenService, TokenType
from app.services.refresh_tokens import RefreshTokenStore


class AuthenticationService:
    def __init__(
        self,
        token_service: TokenService,
        refresh_tokens: RefreshTokenStore,
    ) -> None:
        self._token_service = token_service
        self._refresh_tokens = refresh_tokens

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

    async def refresh(self, refresh_token: str) -> TokenPair:
        claims = self._token_service.decode(
            refresh_token,
            expected_type=TokenType.REFRESH,
        )
        if not await self._refresh_tokens.consume(jti=claims.jti):
            raise AuthenticationError("The refresh token was revoked or already used.")
        return await self.issue_tokens(
            subject=claims.sub,
            roles=claims.roles,
            business_id=claims.business_id,
            device_id=claims.device_id,
        )

    async def logout(self, refresh_token: str) -> None:
        claims = self._token_service.decode(
            refresh_token,
            expected_type=TokenType.REFRESH,
        )
        await self._refresh_tokens.revoke(jti=claims.jti)

    async def _register(self, claims: TokenClaims) -> None:
        await self._refresh_tokens.register(
            jti=claims.jti,
            subject=claims.sub,
            device_id=claims.device_id,
            expires_at=claims.exp,
        )
