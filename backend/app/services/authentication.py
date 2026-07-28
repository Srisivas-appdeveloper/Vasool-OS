from dataclasses import dataclass
from secrets import compare_digest

from app.config import Settings
from app.core.errors import AuthenticationError, ConflictError
from app.models.business import Business
from app.models.user import User
from app.repositories.business import BusinessRepository
from app.repositories.user import UserRepository
from app.security.jwt import TokenClaims, TokenPair, TokenService, TokenType
from app.security.passwords import PasswordHasher
from app.services.refresh_tokens import RefreshTokenStore


@dataclass(frozen=True, slots=True)
class AuthenticatedUser:
    id: str
    display_name: str
    business_id: str
    email: str
    phone: str
    roles: tuple[str, ...]


class AuthenticationService:
    def __init__(
        self,
        token_service: TokenService,
        refresh_tokens: RefreshTokenStore,
        settings: Settings,
        password_hasher: PasswordHasher,
        *,
        user_repository: UserRepository,
        business_repository: BusinessRepository,
    ) -> None:
        self._token_service = token_service
        self._refresh_tokens = refresh_tokens
        self._settings = settings
        self._password_hasher = password_hasher
        self._user_repository = user_repository
        self._business_repository = business_repository

    async def login(
        self,
        *,
        identifier: str,
        password: str,
        device_id: str,
    ) -> tuple[AuthenticatedUser, TokenPair]:
        user_record = await self._user_repository.find_by_identifier(identifier)
        if user_record is not None:
            valid = user_record.status == "active" and self._password_hasher.verify(
                password, user_record.password_hash
            )
            if not valid:
                raise AuthenticationError("The identifier or password is incorrect.")
            user = self._to_authenticated_user(user_record)
            pair = await self.issue_tokens(
                subject=user.id,
                roles=list(user.roles),
                business_id=user.business_id,
                device_id=device_id,
            )
            return user, pair

        # No matching account — fall back to the local-development shortcut,
        # which is itself hard-disabled outside local/test environments (see
        # Settings.validate_production_security).
        settings = self._settings
        configured_identifier = settings.development_login_identifier.casefold()
        password_hash = settings.development_login_password_hash.get_secret_value()
        identifier_matches = compare_digest(identifier.casefold(), configured_identifier)
        password_matches = settings.development_login_enabled and self._password_hasher.verify(
            password, password_hash
        )
        if not identifier_matches or not password_matches:
            raise AuthenticationError("The identifier or password is incorrect.")

        dev_user = AuthenticatedUser(
            id=str(settings.development_login_user_id),
            display_name=settings.development_login_display_name,
            business_id=str(settings.development_login_business_id),
            email=settings.development_login_identifier,
            phone="",
            roles=("owner",),
        )
        pair = await self.issue_tokens(
            subject=dev_user.id,
            roles=list(dev_user.roles),
            business_id=dev_user.business_id,
            device_id=device_id,
        )
        return dev_user, pair

    async def register_business(
        self,
        *,
        business_name: str,
        business_type: str,
        business_mobile: str,
        business_email: str | None,
        gst_number: str | None,
        address: str | None,
        city: str | None,
        state: str | None,
        country: str | None,
        pin_code: str | None,
        full_name: str,
        admin_mobile: str,
        admin_email: str | None,
        username: str,
        password: str,
        device_id: str,
    ) -> tuple[AuthenticatedUser, TokenPair]:
        if await self._user_repository.find_by_identifier(username) is not None:
            raise ConflictError("This username is already taken.")
        if admin_email and await self._user_repository.find_by_identifier(admin_email) is not None:
            raise ConflictError("This email is already registered.")
        if await self._user_repository.find_by_identifier(admin_mobile) is not None:
            raise ConflictError("This mobile number is already registered.")

        business = await self._business_repository.add(
            Business(
                name=business_name,
                business_type=business_type,
                phone=business_mobile,
                email=business_email,
                gst_number=gst_number,
                address=address,
                city=city,
                state=state,
                country=country,
                pin_code=pin_code,
            )
        )
        user_record = await self._user_repository.add(
            User(
                business_id=business.id,
                full_name=full_name,
                username=username,
                email=admin_email,
                phone=admin_mobile,
                password_hash=self._password_hasher.hash(password),
                role="superAdmin",
                status="active",
            )
        )

        user = self._to_authenticated_user(user_record)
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

    def _to_authenticated_user(self, user_record: User) -> AuthenticatedUser:
        return AuthenticatedUser(
            id=str(user_record.id),
            display_name=user_record.full_name,
            business_id=str(user_record.business_id),
            email=user_record.email or "",
            phone=user_record.phone,
            roles=(user_record.role,),
        )

    async def _register(self, claims: TokenClaims) -> None:
        await self._refresh_tokens.register(
            jti=claims.jti,
            subject=claims.sub,
            device_id=claims.device_id,
            expires_at=claims.exp,
        )
