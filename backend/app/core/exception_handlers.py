import logging
from collections.abc import Mapping
from http import HTTPStatus
from typing import Any, cast

from fastapi import FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

from app.core.errors import ApplicationError
from app.middleware.request_context import request_id_context

logger = logging.getLogger("vasool.errors")


def register_exception_handlers(app: FastAPI) -> None:
    app.add_exception_handler(ApplicationError, application_error_handler)
    app.add_exception_handler(RequestValidationError, validation_error_handler)
    app.add_exception_handler(HTTPException, http_error_handler)
    app.add_exception_handler(Exception, unexpected_error_handler)


async def application_error_handler(
    _request: Request,
    error: Exception,
) -> JSONResponse:
    typed_error = cast(ApplicationError, error)
    return _error_response(
        status_code=int(typed_error.status_code),
        code=typed_error.code,
        message=typed_error.message,
        details=typed_error.details,
        headers=(
            {"WWW-Authenticate": "Bearer"}
            if int(typed_error.status_code) == HTTPStatus.UNAUTHORIZED
            else None
        ),
    )


async def validation_error_handler(
    _request: Request,
    error: Exception,
) -> JSONResponse:
    typed_error = cast(RequestValidationError, error)
    # Never return `input`: request values can contain passwords or tokens.
    details = [
        {
            "location": [str(part) for part in item["loc"]],
            "message": item["msg"],
            "type": item["type"],
        }
        for item in typed_error.errors()
    ]
    return _error_response(
        status_code=422,
        code="request_validation_failed",
        message="The request payload is invalid.",
        details=details,
    )


async def http_error_handler(_request: Request, error: Exception) -> JSONResponse:
    typed_error = cast(HTTPException, error)
    message = (
        str(typed_error.detail) if typed_error.detail else "The request could not be completed."
    )
    return _error_response(
        status_code=typed_error.status_code,
        code="http_error",
        message=message,
        headers=typed_error.headers,
    )


async def unexpected_error_handler(
    request: Request,
    _error: Exception,
) -> JSONResponse:
    logger.exception(
        "unhandled_exception",
        extra={
            "request_id": request_id_context.get(),
            "path": request.url.path,
        },
    )
    return _error_response(
        status_code=500,
        code="internal_server_error",
        message="An unexpected error occurred.",
    )


def _error_response(
    *,
    status_code: int,
    code: str,
    message: str,
    details: list[dict[str, Any]] | None = None,
    headers: Mapping[str, str] | None = None,
) -> JSONResponse:
    return JSONResponse(
        status_code=status_code,
        headers=headers,
        content={
            "success": False,
            "error_code": code,
            "message": message,
            "error": {
                "code": code,
                "message": message,
                "details": details or [],
            },
            "request_id": request_id_context.get(),
        },
    )
