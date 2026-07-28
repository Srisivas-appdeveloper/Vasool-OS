from fastapi import APIRouter

from app.api.v1.authentication.router import router as authentication_router
from app.api.v1.collections.router import router as collections_router
from app.api.v1.customers.router import router as customers_router
from app.api.v1.dashboard.router import router as dashboard_router
from app.api.v1.loans.router import router as loans_router
from app.api.v1.reports.router import router as reports_router
from app.api.v1.settings.router import router as settings_router
from app.api.v1.users.router import router as users_router

router = APIRouter()
router.include_router(authentication_router)
router.include_router(customers_router)
router.include_router(collections_router)
router.include_router(loans_router)
router.include_router(reports_router)
router.include_router(dashboard_router)
router.include_router(settings_router)
router.include_router(users_router)
