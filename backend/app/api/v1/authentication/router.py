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
    RegisterBusinessRequest,
    TokenResponse,
)
from app.schemas.common import ApiResponse
from app.security.jwt import TokenPair
from app.services.authentication import AuthenticatedUser, AuthenticationService

router = APIRouter(prefix="/auth", tags=["authentication"])
AuthenticationDependency = Annotated[
    AuthenticationService,
    Depends(get_authentication_service),
]


def _to_response(user: AuthenticatedUser, pair: TokenPair) -> AuthenticationResponse:
    return AuthenticationResponse(
        user=AuthenticatedUserResponse(
            id=user.id,
            display_name=user.display_name,
            business_id=user.business_id,
            email=user.email,
            phone=user.phone,
            roles=list(user.roles),
        ),
        tokens=TokenResponse.model_validate(pair.model_dump()),
    )


@router.post(
    "/login",
    summary="Authenticate with an existing account",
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
    return ApiResponse(data=_to_response(user, pair))


@router.post(
    "/register",
    summary="Register a new business and its Primary Administrator",
)
async def register(
    payload: RegisterBusinessRequest,
    service: AuthenticationDependency,
) -> ApiResponse[AuthenticationResponse]:
    user, pair = await service.register_business(
        business_name=payload.business_name,
        business_type=payload.business_type,
        business_mobile=payload.business_mobile,
        business_email=payload.business_email,
        gst_number=payload.gst_number,
        address=payload.address,
        city=payload.city,
        state=payload.state,
        country=payload.country,
        pin_code=payload.pin_code,
        full_name=payload.full_name,
        admin_mobile=payload.admin_mobile,
        admin_email=payload.admin_email,
        username=payload.username,
        password=payload.password,
        device_id=payload.device_id,
    )
    return ApiResponse(data=_to_response(user, pair))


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
