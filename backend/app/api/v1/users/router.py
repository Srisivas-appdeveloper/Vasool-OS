from uuid import UUID

from fastapi import APIRouter, Depends, status
from pydantic import Field

from app.core.errors import ConflictError, NotFoundError
from app.dependencies.security import CurrentPrincipalDependency, Principal, require_roles
from app.dependencies.services import UserRepositoryDependency
from app.models.user import User
from app.schemas.common import ApiModel, ApiResponse
from app.security.passwords import PasswordHasher

router = APIRouter(prefix="/users", tags=["users"])
_password_hasher = PasswordHasher()


class UserResponse(ApiModel):
    id: str
    business_id: str = Field(alias="businessId")
    full_name: str = Field(alias="fullName")
    username: str
    phone: str
    email: str | None = None
    role: str
    status: str
    created_at: str = Field(alias="createdAt")
    updated_at: str = Field(alias="updatedAt")


class UserListResponse(ApiModel):
    items: list[UserResponse] = Field(default_factory=list)
    total: int = 0
    page: int = 1
    page_size: int = 100


class UpdateCurrentUserRequest(ApiModel):
    full_name: str | None = None
    email: str | None = None
    phone: str | None = None


class CreateUserRequest(ApiModel):
    full_name: str
    username: str
    phone: str
    password: str
    role: str
    email: str | None = None


class UpdateUserRequest(ApiModel):
    full_name: str | None = None
    email: str | None = None
    phone: str | None = None
    role: str | None = None
    status: str | None = None


class ResetPasswordRequest(ApiModel):
    new_password: str


def _to_response(user: User) -> UserResponse:
    return UserResponse(
        id=str(user.id),
        business_id=str(user.business_id),
        full_name=user.full_name,
        username=user.username,
        phone=user.phone,
        email=user.email,
        role=user.role,
        status=user.status,
        created_at=user.created_at.isoformat(),
        updated_at=user.updated_at.isoformat(),
    )


async def _get_own_user(
    principal: Principal,
    user_repository: UserRepositoryDependency,
) -> User:
    user = await user_repository.get(UUID(principal.subject))
    if user is None:
        raise NotFoundError("The authenticated user no longer exists.")
    return user


async def _get_business_user(
    user_id: str,
    principal: Principal,
    user_repository: UserRepositoryDependency,
) -> User:
    user = await user_repository.get(UUID(user_id))
    if user is None or str(user.business_id) != principal.business_id:
        raise NotFoundError("User not found.")
    return user


@router.get("/me")
async def get_current_user(
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
) -> ApiResponse[UserResponse]:
    """Return the currently authenticated user's profile."""
    user = await _get_own_user(principal, user_repository)
    return ApiResponse(data=_to_response(user))


@router.put("/me")
async def update_current_user(
    payload: UpdateCurrentUserRequest,
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
) -> ApiResponse[UserResponse]:
    """Update the currently authenticated user's own profile fields."""
    user = await _get_own_user(principal, user_repository)
    if payload.full_name is not None:
        user.full_name = payload.full_name
    if payload.email is not None:
        user.email = payload.email
    if payload.phone is not None:
        user.phone = payload.phone
    return ApiResponse(data=_to_response(user))


@router.get("")
async def list_users(
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
    page: int = 1,
    page_size: int = 100,
) -> ApiResponse[UserListResponse]:
    """List every user belonging to the authenticated user's business."""
    if not principal.business_id:
        raise NotFoundError("No business is associated with this account.")
    offset = (page - 1) * page_size
    users = await user_repository.list_for_business(
        UUID(principal.business_id),
        offset=offset,
        limit=page_size,
    )
    return ApiResponse(
        data=UserListResponse(
            items=[_to_response(user) for user in users],
            # Phase 1: a page-sized count, not a true total — team sizes are
            # small enough that this is an acceptable simplification for now.
            total=len(users),
            page=page,
            page_size=page_size,
        )
    )


@router.post(
    "",
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(require_roles("superAdmin"))],
)
async def create_user(
    payload: CreateUserRequest,
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
) -> ApiResponse[UserResponse]:
    """Add a team member (Partner/Manager/Collector) to the business."""
    if not principal.business_id:
        raise NotFoundError("No business is associated with this account.")
    if await user_repository.find_by_identifier(payload.username) is not None:
        raise ConflictError("This username is already taken.")
    if payload.email and await user_repository.find_by_identifier(payload.email) is not None:
        raise ConflictError("This email is already registered.")
    if await user_repository.find_by_identifier(payload.phone) is not None:
        raise ConflictError("This mobile number is already registered.")

    user = await user_repository.add(
        User(
            business_id=UUID(principal.business_id),
            full_name=payload.full_name,
            username=payload.username,
            email=payload.email,
            phone=payload.phone,
            password_hash=_password_hasher.hash(payload.password),
            role=payload.role,
            status="active",
        )
    )
    return ApiResponse(data=_to_response(user))


@router.put("/{user_id}", dependencies=[Depends(require_roles("superAdmin"))])
async def update_user(
    user_id: str,
    payload: UpdateUserRequest,
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
) -> ApiResponse[UserResponse]:
    """Edit another user's profile, role, or status (admin-only)."""
    user = await _get_business_user(user_id, principal, user_repository)
    if payload.full_name is not None:
        user.full_name = payload.full_name
    if payload.email is not None:
        user.email = payload.email
    if payload.phone is not None:
        user.phone = payload.phone
    if payload.role is not None:
        user.role = payload.role
    if payload.status is not None:
        user.status = payload.status
    return ApiResponse(data=_to_response(user))


@router.post(
    "/{user_id}/reset-password",
    dependencies=[Depends(require_roles("superAdmin"))],
)
async def reset_password(
    user_id: str,
    payload: ResetPasswordRequest,
    principal: CurrentPrincipalDependency,
    user_repository: UserRepositoryDependency,
) -> ApiResponse[UserResponse]:
    """Reset another user's password (admin-only)."""
    user = await _get_business_user(user_id, principal, user_repository)
    user.password_hash = _password_hasher.hash(payload.new_password)
    return ApiResponse(data=_to_response(user))
