from pydantic import Field

from app.schemas.common import ApiModel
from app.security.jwt import TokenPair


class RefreshTokenRequest(ApiModel):
    refresh_token: str = Field(min_length=20, max_length=4096)


class LogoutRequest(ApiModel):
    refresh_token: str = Field(min_length=20, max_length=4096)


class TokenResponse(TokenPair):
    pass


class LogoutResponse(ApiModel):
    revoked: bool = True
