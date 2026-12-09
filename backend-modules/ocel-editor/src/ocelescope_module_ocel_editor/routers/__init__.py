from fastapi import APIRouter

from ocelescope_module_ocel_editor.routers import edit, info, mappings

router = APIRouter()
router.include_router(mappings.router)
router.include_router(edit.router)
router.include_router(info.router)

__all__ = ["router"]
