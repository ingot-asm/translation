// ============================================================================
//  Translation's registrations (include/registry.inc): the helpers and the
//  builtin objects app() and app('translator') (Translator.<arch>.s). The
//  Blade directives are in Bridge/View/registry.s.
// ============================================================================
.include "ingot.inc"

HELPER "__", _translation_fn___
HELPER "trans", _translation_fn_trans
HELPER "trans_choice", _translation_fn_trans_choice
HELPER "app", _translation_fn_app

OBJ_CLASS OBJ_APP                       /* app(): getLocale … */
METHOD OBJ_APP, "getLocale", _translation_apm_get_locale
METHOD OBJ_APP, "currentLocale", _translation_apm_get_locale
METHOD OBJ_APP, "isLocale", _translation_apm_is_locale

OBJ_CLASS OBJ_TRANSLATOR                /* app('translator') */
METHOD OBJ_TRANSLATOR, "get", _translation_tm_get
METHOD OBJ_TRANSLATOR, "choice", _translation_tm_choice
METHOD OBJ_TRANSLATOR, "has", _translation_tm_has
METHOD OBJ_TRANSLATOR, "getLocale", _translation_apm_get_locale
