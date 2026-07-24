from collections.abc import Callable
from dataclasses import dataclass
from typing import Annotated

from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.errors import AuthenticationError, AuthorizationError
from app.dependencies.services import get_token_service
from app.security.jwt import TokenService, TokenType

bearer_scheme = HTTPBearer(auto_error=False)
CredentialsDependency = Annotated[
    HTTPAuthorizationCredentials | None,
    Depends(bearer_scheme),
]
TokenServiceDependency = Annotated[TokenService, Depends(get_token_service)]


@dataclass(frozen=True, slots=True)
class Principal:
    subject: str
    roles: frozenset[str]
    business_id: str | None


def get_current_principal(
    credentials: CredentialsDependency,
    token_service: TokenServiceDependency,
) -> Principal:
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise AuthenticationError("A bearer access token is required.")
    claims = token_service.decode(
        credentials.credentials,
        expected_type=TokenType.ACCESS,
    )
    return Principal(
        subject=claims.sub,
        roles=frozenset(claims.roles),
        business_id=claims.business_id,
    )


CurrentPrincipalDependency = Annotated[Principal, Depends(get_current_principal)]


def require_roles(*required_roles: str) -> Callable[[Principal], Principal]:
    required = frozenset(required_roles)

    def dependency(
        principal: CurrentPrincipalDependency,
    ) -> Principal:
        if required and principal.roles.isdisjoint(required):
            raise AuthorizationError("The account does not have the required role.")
        return principal

    return dependency
