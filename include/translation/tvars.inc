// ============================================================================
//  translation/tvars.inc — per-thread state of Translation: the locale state and the translator's caches.
//  TVAR name, size[, align]: one copy per thread at context + T<name> (zero at
//  thread start). The build merges the selected modules' files, in layer
//  order, into build/<target>/tvars.inc (tools/modules.sh): scalars (no
//  align argument) first, so TLDG/TSTG reach them, then the arrays.
//  Line-start // comments and trailing /* */ comments only.
// ============================================================================
TVAR _lang_state, 16, 16
TVAR _tr_num, 24, 16
TVAR _lang_cache, 96, 16
TVAR _lang_key, 72, 16
TVAR _lang_path, 1024, 16
