from typing import Annotated

from fastapi import APIRouter, Depends, status

from app.dependencies.services import get_authentication_service
from app.schemas.authentication import (
    LogoutRequest,
    LogoutResponse,
    RefreshTokenRequest,
    TokenResponse,
)
from app.schemas.common import ApiResponse
from app.services.authentication import AuthenticationService

router = APIRouter(prefix="/authentication", tags=["authentication"])
AuthenticationDependency = Annotated[
    AuthenticationService,
    Depends(get_authentication_service),
]


@router.post(
    "/refresh",
    summary="Rotate refresh credentials",
)
async def refresh_token(
    payload: RefreshTokenRequest,
    service: AuthenticationDependency,
) -> ApiResponse[TokenResponse]:
    pair = await service.refresh(payload.refresh_token)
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
    await service.logout(payload.refresh_token)
    return ApiResponse(data=LogoutResponse())
