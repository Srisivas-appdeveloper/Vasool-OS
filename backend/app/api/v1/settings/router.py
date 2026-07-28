from uuid import UUID

from fastapi import APIRouter
from pydantic import Field

from app.core.errors import NotFoundError
from app.dependencies.security import CurrentPrincipalDependency
from app.dependencies.services import BusinessRepositoryDependency, UserRepositoryDependency
from app.models.business import Business
from app.models.user import User
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/settings", tags=["settings"])


class UserProfileResponse(ApiModel):
    id: str = ""
    display_name: str = ""
    email: str | None = None
    phone: str | None = None
    roles: list[str] = Field(default_factory=list)


class BusinessProfileResponse(ApiModel):
    id: str = ""
    business_name: str = ""
    business_type: str = Field(default="", alias="businessType")
    phone: str = ""
    email: str | None = None
    gst_number: str | None = None
    address: str | None = None
    city: str | None = None
    state: str | None = None
    country: str | None = None
    pin_code: str | None = Field(default=None, alias="pinCode")
    logo_path: str | None = Field(default=None, alias="logoPath")


class PreferencesResponse(ApiModel):
    language: str = "en"
    theme: str = "system"
    notifications_enabled: bool = True
    sync_on_wifi_only: bool = False


class SettingsResponse(ApiModel):
    user_profile: UserProfileResponse = UserProfileResponse()
    business_profile: BusinessProfileResponse = BusinessProfileResponse()
    preferences: PreferencesResponse = PreferencesResponse()


class UpdateProfileRequest(ApiModel):
    display_name: str | None = None
    email: str | None = None
    phone: str | None = None


class UpdateBusinessProfileRequest(ApiModel):
    business_name: str | None = None
    business_type: str | None = None
    phone: str | None = None
    email: str | None = None
    gst_number: str | None = None
    address: str | None = None
    city: str | None = None
    state: str | None = None
    country: str | None = None
    pin_code: str | None = None
    logo_path: str | None = None


class UpdatePreferencesRequest(ApiModel):
    language: str | None = None
    theme: str | None = None
    notifications_enabled: bool | None = None
    sync_on_wifi_only: bool | None = None


def _user_response(user: User) -> UserProfileResponse:
    return UserProfileResponse(
        id=str(user.id),
        display_name=user.full_name,
        email=user.email,
        phone=user.phone,
        roles=[user.role],
    )


def _business_response(business: Business) -> BusinessProfileResponse:
    return BusinessProfileResponse(
        id=str(business.id),
        business_name=business.name,
        business_type=business.business_type,
        phone=business.phone,
        email=business.email,
        gst_number=business.gst_number,
        address=business.address,
        city=business.city,
        state=business.state,
        country=business.country,
        pin_code=business.pin_code,
        logo_path=business.logo_path,
    )


@router.get("")
async def get_settings(
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
    business_repository: BusinessRepositoryDependency,
) -> ApiResponse[SettingsResponse]:
    """Return the authenticated user's profile and their business's profile."""
    user = await user_repository.get(UUID(principal.subject))
    if user is None:
        raise NotFoundError("The authenticated user no longer exists.")
    business = await business_repository.get(user.business_id)
    if business is None:
        raise NotFoundError("The business no longer exists.")
    return ApiResponse(
        data=SettingsResponse(
            user_profile=_user_response(user),
            business_profile=_business_response(business),
        )
    )


@router.put("/profile")
async def update_profile(
    payload: UpdateProfileRequest,
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
) -> ApiResponse[UserProfileResponse]:
    """Update the authenticated user's own profile fields."""
    user = await user_repository.get(UUID(principal.subject))
    if user is None:
        raise NotFoundError("The authenticated user no longer exists.")
    if payload.display_name is not None:
        user.full_name = payload.display_name
    if payload.email is not None:
        user.email = payload.email
    if payload.phone is not None:
        user.phone = payload.phone
    return ApiResponse(data=_user_response(user))


@router.put("/business")
async def update_business_profile(
    payload: UpdateBusinessProfileRequest,
    principal: CurrentPrincipalDependency,
    business_repository: BusinessRepositoryDependency,
) -> ApiResponse[BusinessProfileResponse]:
    """Update the authenticated user's business profile."""
    business_id = UUID(principal.business_id) if principal.business_id else None
    business = await business_repository.get(business_id) if business_id else None
    if business is None:
        raise NotFoundError("The business no longer exists.")
    if payload.business_name is not None:
        business.name = payload.business_name
    if payload.business_type is not None:
        business.business_type = payload.business_type
    if payload.phone is not None:
        business.phone = payload.phone
    if payload.email is not None:
        business.email = payload.email
    if payload.gst_number is not None:
        business.gst_number = payload.gst_number
    if payload.address is not None:
        business.address = payload.address
    if payload.city is not None:
        business.city = payload.city
    if payload.state is not None:
        business.state = payload.state
    if payload.country is not None:
        business.country = payload.country
    if payload.pin_code is not None:
        business.pin_code = payload.pin_code
    if payload.logo_path is not None:
        business.logo_path = payload.logo_path
    return ApiResponse(data=_business_response(business))


@router.put("/preferences")
async def update_preferences(
    payload: UpdatePreferencesRequest,
) -> ApiResponse[PreferencesResponse]:
    """Update user preferences.

    Preferences (language/theme/notifications) are device-local settings in
    this product stage — there is no backend model for them yet. This
    endpoint just echoes the submitted values back so the mobile client's
    existing best-effort sync call doesn't fail; it does not persist them.
    """
    return ApiResponse(
        data=PreferencesResponse(
            language=payload.language or "en",
            theme=payload.theme or "system",
            notifications_enabled=(
                payload.notifications_enabled if payload.notifications_enabled is not None else True
            ),
            sync_on_wifi_only=payload.sync_on_wifi_only or False,
        )
    )
