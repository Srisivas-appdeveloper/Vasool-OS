from datetime import datetime
from uuid import uuid4

import pytest

from app.config import Settings
from app.core.errors import AuthenticationError, ConflictError
from app.models.business import Business
from app.models.user import User
from app.security.jwt import TokenService
from app.security.passwords import PasswordHasher
from app.services.authentication import AuthenticationService


class MemoryRefreshTokenStore:
    def __init__(self) -> None:
        self.tokens: set[str] = set()

    async def register(
        self,
        *,
        jti: str,
        subject: str,
        device_id: str | None,
        expires_at: datetime,
    ) -> None:
        del subject, device_id, expires_at
        self.tokens.add(jti)

    async def consume(self, *, jti: str) -> bool:
        if jti not in self.tokens:
            return False
        self.tokens.remove(jti)
        return True

    async def revoke(self, *, jti: str) -> None:
        self.tokens.discard(jti)


class MemoryUserRepository:
    def __init__(self) -> None:
        self.users: dict[str, User] = {}

    async def find_by_identifier(self, identifier: str) -> User | None:
        normalized = identifier.strip().lower()
        for user in self.users.values():
            if (
                user.username.lower() == normalized
                or (user.email and user.email.lower() == normalized)
                or user.phone == identifier.strip()
            ):
                return user
        return None

    async def add(self, model: User) -> User:
        if model.id is None:
            model.id = uuid4()
        self.users[str(model.id)] = model
        return model


class MemoryBusinessRepository:
    def __init__(self) -> None:
        self.businesses: dict[str, Business] = {}

    async def add(self, model: Business) -> Business:
        if model.id is None:
            model.id = uuid4()
        self.businesses[str(model.id)] = model
        return model


@pytest.fixture
def hasher() -> PasswordHasher:
    return PasswordHasher(rounds=4)


@pytest.fixture
def user_repository() -> MemoryUserRepository:
    return MemoryUserRepository()


@pytest.fixture
def business_repository() -> MemoryBusinessRepository:
    return MemoryBusinessRepository()


@pytest.fixture
def service(
    hasher: PasswordHasher,
    user_repository: MemoryUserRepository,
    business_repository: MemoryBusinessRepository,
) -> AuthenticationService:
    settings = Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-secret-that-is-longer-than-thirty-two-characters",
        development_login_enabled=True,
        development_login_password_hash=hasher.hash("VasoolDev#2026"),
    )
    return AuthenticationService(
        TokenService(settings),
        MemoryRefreshTokenStore(),
        settings,
        hasher,
        user_repository=user_repository,  # type: ignore[arg-type]
        business_repository=business_repository,  # type: ignore[arg-type]
    )


async def test_development_login_issues_device_bound_session(
    service: AuthenticationService,
) -> None:
    user, pair = await service.login(
        identifier="OWNER@VASOOL.LOCAL",
        password="VasoolDev#2026",
        device_id="device-123",
    )

    assert user.display_name == "Vasool Owner"
    assert user.roles == ("owner",)
    assert pair.business_id == user.business_id


async def test_development_login_rejects_invalid_password(
    service: AuthenticationService,
) -> None:
    with pytest.raises(AuthenticationError, match="identifier or password"):
        await service.login(
            identifier="owner@vasool.local",
            password="incorrect-password",
            device_id="device-123",
        )


async def test_refresh_rotates_token_and_rejects_replay(
    service: AuthenticationService,
) -> None:
    initial = await service.issue_tokens(
        subject="user-1",
        roles=["collector"],
        business_id="business-1",
        device_id="device-1",
    )

    rotated = await service.refresh(initial.refresh_token)

    assert rotated.refresh_token != initial.refresh_token
    with pytest.raises(AuthenticationError, match="revoked or already used"):
        await service.refresh(initial.refresh_token)


async def test_logout_revokes_refresh_token(
    service: AuthenticationService,
) -> None:
    pair = await service.issue_tokens(
        subject="user-1",
        roles=[],
        business_id=None,
        device_id=None,
    )

    await service.logout(pair.refresh_token)

    with pytest.raises(AuthenticationError):
        await service.refresh(pair.refresh_token)


async def test_refresh_rejects_a_different_device(
    service: AuthenticationService,
) -> None:
    pair = await service.issue_tokens(
        subject="user-1",
        roles=["owner"],
        business_id="business-1",
        device_id="device-123",
    )

    with pytest.raises(AuthenticationError, match="not valid for this device"):
        await service.refresh(pair.refresh_token, device_id="device-456")


async def test_register_business_creates_business_and_admin_user(
    service: AuthenticationService,
    business_repository: MemoryBusinessRepository,
) -> None:
    user, pair = await service.register_business(
        business_name="Test Traders",
        business_type="financeCompany",
        business_mobile="9876543210",
        business_email=None,
        gst_number=None,
        address=None,
        city=None,
        state=None,
        country=None,
        pin_code=None,
        full_name="Kumar",
        admin_mobile="9876543211",
        admin_email="kumar@example.com",
        username="kumar123",
        password="Sup3r!Secret",
        device_id="device-1",
    )

    assert user.display_name == "Kumar"
    assert user.roles == ("superAdmin",)
    assert user.business_id in business_repository.businesses
    assert pair.business_id == user.business_id


async def test_register_business_rejects_a_taken_username(
    service: AuthenticationService,
) -> None:
    await service.register_business(
        business_name="Test Traders",
        business_type="financeCompany",
        business_mobile="9876543210",
        business_email=None,
        gst_number=None,
        address=None,
        city=None,
        state=None,
        country=None,
        pin_code=None,
        full_name="Kumar",
        admin_mobile="9876543211",
        admin_email=None,
        username="kumar123",
        password="Sup3r!Secret",
        device_id="device-1",
    )

    with pytest.raises(ConflictError, match="username"):
        await service.register_business(
            business_name="Other Traders",
            business_type="financeCompany",
            business_mobile="9000000000",
            business_email=None,
            gst_number=None,
            address=None,
            city=None,
            state=None,
            country=None,
            pin_code=None,
            full_name="Bala",
            admin_mobile="9000000001",
            admin_email=None,
            username="kumar123",
            password="AnotherPass1!",
            device_id="device-2",
        )


async def test_login_authenticates_against_a_real_user_record(
    service: AuthenticationService,
) -> None:
    await service.register_business(
        business_name="Test Traders",
        business_type="financeCompany",
        business_mobile="9876543210",
        business_email=None,
        gst_number=None,
        address=None,
        city=None,
        state=None,
        country=None,
        pin_code=None,
        full_name="Kumar",
        admin_mobile="9876543211",
        admin_email=None,
        username="kumar123",
        password="Sup3r!Secret",
        device_id="device-1",
    )

    user, _ = await service.login(
        identifier="kumar123",
        password="Sup3r!Secret",
        device_id="device-1",
    )

    assert user.display_name == "Kumar"
    assert user.roles == ("superAdmin",)


async def test_login_rejects_a_real_user_with_the_wrong_password(
    service: AuthenticationService,
) -> None:
    await service.register_business(
        business_name="Test Traders",
        business_type="financeCompany",
        business_mobile="9876543210",
        business_email=None,
        gst_number=None,
        address=None,
        city=None,
        state=None,
        country=None,
        pin_code=None,
        full_name="Kumar",
        admin_mobile="9876543211",
        admin_email=None,
        username="kumar123",
        password="Sup3r!Secret",
        device_id="device-1",
    )

    with pytest.raises(AuthenticationError, match="identifier or password"):
        await service.login(
            identifier="kumar123",
            password="wrong-password",
            device_id="device-1",
        )
