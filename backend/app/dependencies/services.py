from typing import Annotated

from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.config import Settings
from app.core.runtime import Runtime
from app.dependencies.database import get_database_session
from app.dependencies.runtime import get_runtime
from app.repositories.audit_log import AuditLogRepository
from app.repositories.business import BusinessRepository
from app.repositories.collection import CollectionRepository
from app.repositories.customer import CustomerRepository, LoanRepository
from app.repositories.sync_log import SyncLogRepository
from app.repositories.user import UserRepository
from app.security.jwt import TokenService
from app.security.passwords import PasswordHasher
from app.services.authentication import AuthenticationService
from app.services.refresh_tokens import RedisRefreshTokenStore

RuntimeDependency = Annotated[Runtime, Depends(get_runtime)]
SessionDependency = Annotated[AsyncSession, Depends(get_database_session)]


def get_user_repository(session: SessionDependency) -> UserRepository:
    return UserRepository(session)


def get_business_repository(session: SessionDependency) -> BusinessRepository:
    return BusinessRepository(session)


def get_customer_repository(session: SessionDependency) -> CustomerRepository:
    return CustomerRepository(session)


def get_loan_repository(session: SessionDependency) -> LoanRepository:
    return LoanRepository(session)


def get_collection_repository(session: SessionDependency) -> CollectionRepository:
    return CollectionRepository(session)


def get_audit_log_repository(session: SessionDependency) -> AuditLogRepository:
    return AuditLogRepository(session)


def get_sync_log_repository(session: SessionDependency) -> SyncLogRepository:
    return SyncLogRepository(session)


UserRepositoryDependency = Annotated[UserRepository, Depends(get_user_repository)]
BusinessRepositoryDependency = Annotated[BusinessRepository, Depends(get_business_repository)]
CustomerRepositoryDependency = Annotated[CustomerRepository, Depends(get_customer_repository)]
LoanRepositoryDependency = Annotated[LoanRepository, Depends(get_loan_repository)]
CollectionRepositoryDependency = Annotated[CollectionRepository, Depends(get_collection_repository)]
AuditLogRepositoryDependency = Annotated[AuditLogRepository, Depends(get_audit_log_repository)]
SyncLogRepositoryDependency = Annotated[SyncLogRepository, Depends(get_sync_log_repository)]


def get_settings_from_runtime(
    runtime: RuntimeDependency,
) -> Settings:
    return runtime.settings


SettingsDependency = Annotated[Settings, Depends(get_settings_from_runtime)]


def get_token_service(
    settings: SettingsDependency,
) -> TokenService:
    return TokenService(settings)


TokenServiceDependency = Annotated[TokenService, Depends(get_token_service)]


def get_authentication_service(
    runtime: RuntimeDependency,
    token_service: TokenServiceDependency,
    user_repository: UserRepositoryDependency,
    business_repository: BusinessRepositoryDependency,
) -> AuthenticationService:
    return AuthenticationService(
        token_service,
        RedisRefreshTokenStore(runtime.redis, runtime.settings),
        runtime.settings,
        PasswordHasher(),
        user_repository=user_repository,
        business_repository=business_repository,
    )
