from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.trustedhost import TrustedHostMiddleware

from app.api.health import router as health_router
from app.api.v1.router import router as api_v1_router
from app.config import Settings, get_settings
from app.core.exception_handlers import register_exception_handlers
from app.core.logging import configure_logging
from app.core.runtime import Runtime
from app.middleware.rate_limit import RateLimitMiddleware
from app.middleware.request_context import RequestContextMiddleware
from app.middleware.request_logging import RequestLoggingMiddleware
from app.middleware.security_headers import SecurityHeadersMiddleware
from app.services.rate_limits import RedisFixedWindowRateLimiter


def create_app(settings: Settings | None = None) -> FastAPI:
    configured = settings or get_settings()
    configure_logging(configured)
    runtime = Runtime(configured)

    @asynccontextmanager
    async def lifespan(application: FastAPI) -> AsyncIterator[None]:
        application.state.runtime = runtime
        yield
        await runtime.close()

    application = FastAPI(
        title=configured.app_name,
        version=configured.app_version,
        description=("Offline-first collection management API. Vasool OS is not lending software."),
        docs_url="/docs" if configured.docs_enabled else None,
        redoc_url="/redoc" if configured.docs_enabled else None,
        openapi_url="/openapi.json" if configured.docs_enabled else None,
        lifespan=lifespan,
    )
    application.state.runtime = runtime

    application.add_middleware(
        CORSMiddleware,
        allow_origins=[str(origin).rstrip("/") for origin in configured.cors_origins],
        allow_credentials=False,
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
        allow_headers=["Authorization", "Content-Type", "X-Request-ID"],
        expose_headers=["X-Request-ID", "X-RateLimit-Remaining"],
    )
    allowed_hosts = configured.trusted_hosts
    if not configured.is_production and "*" not in allowed_hosts:
        allowed_hosts = list(allowed_hosts) + ["*"]

    application.add_middleware(
        TrustedHostMiddleware,
        allowed_hosts=allowed_hosts,
    )
    application.add_middleware(
        RateLimitMiddleware,
        limiter=RedisFixedWindowRateLimiter(runtime.redis, configured),
        settings=configured,
    )
    application.add_middleware(
        SecurityHeadersMiddleware,
        enabled=configured.secure_headers_enabled,
    )
    application.add_middleware(RequestLoggingMiddleware)
    application.add_middleware(RequestContextMiddleware)

    register_exception_handlers(application)
    application.include_router(health_router)
    application.include_router(api_v1_router, prefix=configured.api_v1_prefix)
    return application


app = create_app()
