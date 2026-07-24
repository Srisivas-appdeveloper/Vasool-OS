from starlette.types import ASGIApp, Message, Receive, Scope, Send


class SecurityHeadersMiddleware:
    def __init__(self, app: ASGIApp, *, enabled: bool = True) -> None:
        self._app = app
        self._enabled = enabled

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        async def send_with_headers(message: Message) -> None:
            if self._enabled and message["type"] == "http.response.start":
                headers = message.setdefault("headers", [])
                headers.extend(
                    [
                        (b"cache-control", b"no-store"),
                        (b"cross-origin-opener-policy", b"same-origin"),
                        (b"cross-origin-resource-policy", b"same-origin"),
                        (
                            b"content-security-policy",
                            (
                                b"default-src 'none'; "
                                b"script-src https://cdn.jsdelivr.net; "
                                b"style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; "
                                b"img-src 'self' data: https://fastapi.tiangolo.com; "
                                b"connect-src 'self'; frame-ancestors 'none'"
                            ),
                        ),
                        (
                            b"permissions-policy",
                            b"camera=(), microphone=(), geolocation=()",
                        ),
                        (b"referrer-policy", b"no-referrer"),
                        (
                            b"strict-transport-security",
                            b"max-age=31536000; includeSubDomains",
                        ),
                        (b"x-content-type-options", b"nosniff"),
                        (b"x-frame-options", b"DENY"),
                    ]
                )
            await send(message)

        await self._app(scope, receive, send_with_headers)
