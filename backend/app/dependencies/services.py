from typing import Annotated

from fastapi import Depends

from app.config import Settings
from app.core.runtime import Runtime
from app.dependencies.runtime import get_runtime
from app.security.jwt import TokenService
from app.security.passwords import PasswordHasher
from app.services.authentication import AuthenticationService
from app.services.refresh_tokens import RedisRefreshTokenStore

RuntimeDependency = Annotated[Runtime, Depends(get_runtime)]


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
) -> AuthenticationService:
    return AuthenticationService(
        token_service,
        RedisRefreshTokenStore(runtime.redis, runtime.settings),
        runtime.settings,
        PasswordHasher(),
    )
