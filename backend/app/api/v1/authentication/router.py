from typing import Annotated

from fastapi import APIRouter, Depends, status

from app.dependencies.services import get_authentication_service
from app.schemas.authentication import (
    AuthenticatedUserResponse,
    AuthenticationResponse,
    LoginRequest,
    LogoutRequest,
    LogoutResponse,
    RefreshTokenRequest,
    TokenResponse,
)
from app.schemas.common import ApiResponse
from app.services.authentication import AuthenticationService

router = APIRouter(prefix="/auth", tags=["authentication"])
AuthenticationDependency = Annotated[
    AuthenticationService,
    Depends(get_authentication_service),
]


@router.post(
    "/login",
    summary="Create a local development session",
)
async def login(
    payload: LoginRequest,
    service: AuthenticationDependency,
) -> ApiResponse[AuthenticationResponse]:
    user, pair = await service.login(
        identifier=payload.identifier,
        password=payload.password,
        device_id=payload.device_id,
    )
    return ApiResponse(
        data=AuthenticationResponse(
            user=AuthenticatedUserResponse(
                id=user.id,
                display_name=user.display_name,
                business_id=user.business_id,
                email=user.email,
                roles=list(user.roles),
            ),
            tokens=TokenResponse.model_validate(pair.model_dump()),
        )
    )


@router.post(
    "/refresh",
    summary="Rotate refresh credentials",
)
async def refresh_token(
    payload: RefreshTokenRequest,
    service: AuthenticationDependency,
) -> ApiResponse[TokenResponse]:
    pair = await service.refresh(payload.refresh_token, device_id=payload.device_id)
    return ApiResponse(data=TokenResponse.model_validate(pair.model_dump()))


@router.post(
    "/logout",
    status_code=status.HTTP_200_OK,
    summary="Revoke a refresh credential",
)
async def logout(
    payload: LogoutRequest,
    service: AuthenticationDependency,
) -> ApiResponse[LogoutResponse]:
    await service.logout(payload.refresh_token, device_id=payload.device_id)
    return ApiResponse(data=LogoutResponse())
