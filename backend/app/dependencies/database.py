from collections.abc import AsyncIterator
from typing import Annotated

from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.runtime import Runtime
from app.dependencies.runtime import get_runtime

RuntimeDependency = Annotated[Runtime, Depends(get_runtime)]


async def get_database_session(
    runtime: RuntimeDependency,
) -> AsyncIterator[AsyncSession]:
    async for session in runtime.database.session():
        yield session
