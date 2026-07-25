from fastapi import APIRouter, status

from app.dependencies.security import CurrentPrincipalDependency
from app.schemas.common import ApiModel, ApiResponse

router = APIRouter(prefix="/users", tags=["users"])


class UserResponse(ApiModel):
    id: str
    display_name: str = ""
    email: str | None = None
    phone: str | None = None
    status: str = "active"
    roles: list[str] = []
    business_id: str | None = None
    created_at: str = ""
    updated_at: str = ""


@router.get("/me")
async def get_current_user(
    principal: CurrentPrincipalDependency,
) -> ApiResponse[UserResponse]:
    """Return the currently authenticated user's profile."""
    return ApiResponse(
        data=UserResponse(
            id=principal.subject,
            roles=list(principal.roles),
            business_id=principal.business_id,
        )
    )


@router.put("/me")
async def update_current_user(
    payload: dict,
    principal: CurrentPrincipalDependency,
) -> ApiResponse[UserResponse]:
    """Update the currently authenticated user's profile."""
    from datetime import datetime, timezone

    now = datetime.now(timezone.utc).isoformat()
    return ApiResponse(
        data=UserResponse(
            id=principal.subject,
            display_name=payload.get("display_name", ""),
            email=payload.get("email"),
            phone=payload.get("phone"),
            roles=list(principal.roles),
            business_id=principal.business_id,
            updated_at=now,
        )
    )
