from fastapi.testclient import TestClient


def test_openapi_exposes_only_implemented_business_safe_routes(
    client: TestClient,
) -> None:
    document = client.get("/openapi.json").json()
    paths = document["paths"]

    assert "/health/live" in paths
    assert "/health/ready" in paths
    assert "/api/v1/auth/login" in paths
    assert "/api/v1/auth/refresh" in paths
    assert "/api/v1/auth/logout" in paths
    assert not any("/customers" in path for path in paths)
    assert not any("/collections" in path for path in paths)
