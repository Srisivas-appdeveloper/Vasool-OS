from pydantic import Field

from app.schemas.common import ApiModel
from app.security.jwt import TokenPair


class LoginRequest(ApiModel):
    identifier: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=8, max_length=128)
    device_id: str = Field(min_length=8, max_length=200)


class RegisterBusinessRequest(ApiModel):
    business_name: str = Field(min_length=1, max_length=200)
    business_type: str = Field(min_length=1, max_length=50)
    business_mobile: str = Field(min_length=1, max_length=20)
    business_email: str | None = Field(default=None, max_length=255)
    gst_number: str | None = Field(default=None, max_length=20)
    address: str | None = Field(default=None, max_length=500)
    city: str | None = Field(default=None, max_length=100)
    state: str | None = Field(default=None, max_length=100)
    country: str | None = Field(default=None, max_length=100)
    pin_code: str | None = Field(default=None, max_length=20)
    full_name: str = Field(min_length=1, max_length=200)
    admin_mobile: str = Field(min_length=1, max_length=20)
    admin_email: str | None = Field(default=None, max_length=255)
    username: str = Field(min_length=3, max_length=100)
    password: str = Field(min_length=8, max_length=128)
    device_id: str = Field(min_length=8, max_length=200)


class RefreshTokenRequest(ApiModel):
    refresh_token: str = Field(min_length=20, max_length=4096)
    device_id: str = Field(min_length=8, max_length=200)


class LogoutRequest(ApiModel):
    refresh_token: str = Field(min_length=20, max_length=4096)
    device_id: str = Field(min_length=8, max_length=200)


class TokenResponse(TokenPair):
    pass


class AuthenticatedUserResponse(ApiModel):
    id: str
    display_name: str
    business_id: str
    phone: str | None = None
    email: str | None = None
    roles: list[str]


class AuthenticationResponse(ApiModel):
    user: AuthenticatedUserResponse
    tokens: TokenResponse


class LogoutResponse(ApiModel):
    revoked: bool = True
