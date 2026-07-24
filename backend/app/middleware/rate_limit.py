import hashlib
import logging

from starlette.datastructures import Headers
from starlette.responses import JSONResponse
from starlette.types import ASGIApp, Message, Receive, Scope, Send

from app.config import Settings
from app.middleware.request_context import request_id_context
from app.services.rate_limits import RedisFixedWindowRateLimiter

logger = logging.getLogger("vasool.rate_limit")


class RateLimitMiddleware:
    def __init__(
        self,
        app: ASGIApp,
        *,
        limiter: RedisFixedWindowRateLimiter,
        settings: Settings,
    ) -> None:
        self._app = app
        self._limiter = limiter
        self._enabled = settings.rate_limit_enabled
        self._api_prefix = settings.api_v1_prefix

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if (
            not self._enabled
            or scope["type"] != "http"
            or not scope["path"].startswith(self._api_prefix)
        ):
            await self._app(scope, receive, send)
            return

        headers = Headers(scope=scope)
        client_host = scope.get("client", ("unknown", 0))[0]
        identity = hashlib.sha256(
            f"{client_host}:{scope['path']}:{headers.get('user-agent', '')}".encode()
        ).hexdigest()
        try:
            decision = await self._limiter.check(identity)
        except Exception:
            # Availability wins on limiter failure; perimeter limits remain active.
            logger.warning("rate_limiter_unavailable", exc_info=True)
            await self._app(scope, receive, send)
            return
        if not decision.allowed:
            response = JSONResponse(
                status_code=429,
                content={
                    "error": {
                        "code": "rate_limit_exceeded",
                        "message": "Too many requests. Try again later.",
                        "details": [],
                    },
                    "request_id": request_id_context.get(),
                },
                headers={"Retry-After": str(decision.retry_after_seconds)},
            )
            await response(scope, receive, send)
            return

        async def send_with_limit_headers(message: Message) -> None:
            if message["type"] == "http.response.start":
                message.setdefault("headers", []).append(
                    (b"x-ratelimit-remaining", str(decision.remaining).encode())
                )
            await send(message)

        await self._app(scope, receive, send_with_limit_headers)
