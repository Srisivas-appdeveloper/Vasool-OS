from fastapi import APIRouter, status

from app.dependencies.security import CurrentPrincipalDependency
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/settings", tags=["settings"])


class UserProfileResponse(ApiModel):
    id: str = ""
    display_name: str = ""
    email: str | None = None
    phone: str | None = None
    roles: list[str] = []


class BusinessProfileResponse(ApiModel):
    id: str = ""
    name: str = ""
    address: str | None = None
    phone: str | None = None
    email: str | None = None
    currency: str = "INR"


class PreferencesResponse(ApiModel):
    language: str = "en"
    theme: str = "system"
    notifications_enabled: bool = True
    sync_on_wifi_only: bool = False


class SettingsResponse(ApiModel):
    user: UserProfileResponse = UserProfileResponse()
    business: BusinessProfileResponse = BusinessProfileResponse()
    preferences: PreferencesResponse = PreferencesResponse()


@router.get("")
async def get_settings(
    principal: CurrentPrincipalDependency,
) -> ApiResponse[SettingsResponse]:
    """Return all settings for the authenticated user."""
    return ApiResponse(
        data=SettingsResponse(
            user=UserProfileResponse(
                id=principal.subject,
                roles=list(principal.roles),
            ),
            business=BusinessProfileResponse(
                id=principal.business_id or "",
            ),
        )
    )


@router.put("/profile")
async def update_profile(
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[UserProfileResponse]:
    """Update the authenticated user's profile."""
    return ApiResponse(
        data=UserProfileResponse(
            id=principal.subject,
            display_name=payload.get("display_name", ""),
            email=payload.get("email"),
            phone=payload.get("phone"),
            roles=list(principal.roles),
        )
    )


@router.put("/business")
async def update_business_profile(
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[BusinessProfileResponse]:
    """Update business profile settings."""
    return ApiResponse(
        data=BusinessProfileResponse(
            id=principal.business_id or "",
            name=payload.get("name", ""),
            address=payload.get("address"),
            phone=payload.get("phone"),
            email=payload.get("email"),
        )
    )


@router.put("/preferences")
async def update_preferences(
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[PreferencesResponse]:
    """Update user preferences."""
    return ApiResponse(
        data=PreferencesResponse(
            language=payload.get("language", "en"),
            theme=payload.get("theme", "system"),
            notifications_enabled=payload.get("notifications_enabled", True),
            sync_on_wifi_only=payload.get("sync_on_wifi_only", False),
        )
    )
