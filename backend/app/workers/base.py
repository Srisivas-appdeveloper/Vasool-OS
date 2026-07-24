from typing import Protocol


class BackgroundJob(Protocol):
    async def run(self) -> None: ...
