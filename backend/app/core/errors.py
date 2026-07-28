from http import HTTPStatus
from typing import Any


class ApplicationError(Exception):
    status_code = HTTPStatus.BAD_REQUEST
    code = "application_error"

    def __init__(
        self,
        message: str,
        *,
        details: list[dict[str, Any]] | None = None,
        code: str | None = None,
    ) -> None:
        super().__init__(message)
        self.message = message
        self.details = details or []
        if code is not None:
            self.code = code


class AuthenticationError(ApplicationError):
    status_code = HTTPStatus.UNAUTHORIZED
    code = "authentication_failed"


class AuthorizationError(ApplicationError):
    status_code = HTTPStatus.FORBIDDEN
    code = "permission_denied"


class ConflictError(ApplicationError):
    status_code = HTTPStatus.CONFLICT
    code = "conflict"


class NotFoundError(ApplicationError):
    status_code = HTTPStatus.NOT_FOUND
    code = "not_found"


class ValidationError(ApplicationError):
    status_code = HTTPStatus.UNPROCESSABLE_ENTITY
    code = "validation_error"


class RateLimitError(ApplicationError):
    status_code = HTTPStatus.TOO_MANY_REQUESTS
    code = "rate_limit_exceeded"
