// ============================================================================
//  Translation's registrations (include/registry.inc): the helpers and the
//  builtin objects app() and app('translator') (Translator.<arch>.s). The
//  Blade directives are in Bridge/View/registry.s.
// ============================================================================
.include "ingot.inc"

HELPER "__", _fn___
HELPER "trans", _fn_trans
HELPER "trans_choice", _fn_trans_choice
HELPER "app", _fn_app

OBJ_CLASS OBJ_APP                       /* app(): getLocale … */
METHOD OBJ_APP, "getLocale", _apm_get_locale
METHOD OBJ_APP, "currentLocale", _apm_get_locale
METHOD OBJ_APP, "isLocale", _apm_is_locale

OBJ_CLASS OBJ_TRANSLATOR                /* app('translator') */
METHOD OBJ_TRANSLATOR, "get", _tm_get
METHOD OBJ_TRANSLATOR, "choice", _tm_choice
METHOD OBJ_TRANSLATOR, "has", _tm_has
METHOD OBJ_TRANSLATOR, "getLocale", _apm_get_locale
