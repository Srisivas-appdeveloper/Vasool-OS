from typing import Any

from pydantic import BaseModel, ConfigDict, Field


class ApiModel(BaseModel):
    model_config = ConfigDict(
        from_attributes=True,
        populate_by_name=True,
        str_strip_whitespace=True,
    )


class ApiResponse[DataT](ApiModel):
    data: DataT
    request_id: str | None = None


class ErrorBody(ApiModel):
    code: str
    message: str
    details: list[dict[str, Any]] = Field(default_factory=list)


class ErrorResponse(ApiModel):
    error: ErrorBody
    request_id: str | None = None
