import logging
import time

from starlette.types import ASGIApp, Message, Receive, Scope, Send

from app.middleware.request_context import request_id_context

logger = logging.getLogger("vasool.http")
audit_logger = logging.getLogger("vasool.audit")


class RequestLoggingMiddleware:
    def __init__(self, app: ASGIApp) -> None:
        self._app = app

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self._app(scope, receive, send)
            return
        started = time.perf_counter()
        status_code = 500

        async def capture_status(message: Message) -> None:
            nonlocal status_code
            if message["type"] == "http.response.start":
                status_code = message["status"]
            await send(message)

        try:
            await self._app(scope, receive, capture_status)
        finally:
            duration_ms = round((time.perf_counter() - started) * 1000, 2)
            method = scope["method"]
            context = {
                "request_id": request_id_context.get(),
                "method": method,
                "path": scope["path"],
                "status_code": status_code,
                "duration_ms": duration_ms,
            }
            logger.info("request_completed", extra=context)
            if method in {"POST", "PUT", "PATCH", "DELETE"}:
                audit_logger.info("mutation_request", extra=context)
