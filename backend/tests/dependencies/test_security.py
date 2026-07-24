import pytest

from app.core.errors import AuthorizationError
from app.dependencies.security import Principal, require_roles


def test_role_dependency_accepts_any_required_role() -> None:
    dependency = require_roles("owner", "manager")
    principal = Principal(
        subject="user-1",
        roles=frozenset({"manager"}),
        business_id="business-1",
    )

    assert dependency(principal) is principal


def test_role_dependency_rejects_unrelated_roles() -> None:
    dependency = require_roles("owner")
    principal = Principal(
        subject="user-1",
        roles=frozenset({"collector"}),
        business_id="business-1",
    )

    with pytest.raises(AuthorizationError):
        dependency(principal)
