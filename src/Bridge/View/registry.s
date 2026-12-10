// ============================================================================
//  The Translation/View bridge's registrations (include/registry.inc): the
//  translation directives (Directives.<arch>.s) and the per-request reset of
//  the translator's cache, run by View's _view_reset.
// ============================================================================
.include "ingot.inc"
.include "view.inc"

// @lang without arguments or with [replacements] opens a capture that
// @endlang translates
DIRECTIVE "lang", _translation_bd_lang, DK_NONE
DIRECTIVE "endlang", _translation_bd_endlang, DK_NONE
DIRECTIVE "choice", _translation_bd_choice, DK_NONE

HOOK HOOK_VIEW_RESET, 0, _translation_lang_reset     /* the loaded lang files are per request */
