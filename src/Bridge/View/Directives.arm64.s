// ============================================================================
//  Translation's Blade directives — the Translation/View bridge: @lang …
//  @endlang, @choice (registered in registry.s here). Uses Translation
//  (_translation_fn___, _translation_fn_trans_choice, _translation_get, _translation_tr_trim) and the View directive
//  API (_view_dir_args, _view_arg_arr, _view_cap_begin/_end, _view_tok_next; include/view.inc).
// ============================================================================
.include "ingot.inc"
.include "view.inc"

SECTION_CSTRING
l_lang:      .asciz "lang"

SECTION_TEXT
.p2align 2

// ---------------------------------------------------------------------------
//  directives: cursor handler(at, end), _dir_tok parsed
// ---------------------------------------------------------------------------
// (argv, argc) _tr_dir_argv() — the directive's arguments as value slots
_tr_dir_argv:
    ENTER
    bl _view_dir_args
    cbz x0, 8f
    mov x19, x0
    ldr x20, [x19, #ARR_COUNT]
    cbz x20, 8f
    mov x9, #SLOT_SIZE
    mul x0, x20, x9
    bl _core_arena_alloc
    cbz x0, 8f
    ldr x9, [x19, #ARR_ENTRIES]
    add x9, x9, #ENT_VAL
    mov x10, x0
    mov x11, x20
1:  ldp x12, x13, [x9]
    ldr x14, [x9, #16]
    stp x12, x13, [x10]
    str x14, [x10, #16]
    add x9, x9, #ENT_SIZE
    add x10, x10, #SLOT_SIZE
    subs x11, x11, #1
    b.ne 1b
    mov x1, x20
    LEAVE
8:  mov x0, #0
    mov x1, #0
    LEAVE

// void _tr_echo_str(t, a, b) — echo a V_STR result unescaped (leaf tail)
_tr_echo_str:
    cmp x0, #V_STR
    b.ne 1f
    mov x0, x1
    mov x1, x2
    b _http_echo
1:  ret

// @lang(key, replace, locale) — echo app('translator')->get(...), unescaped.
// @lang / @lang([replacements]) ... @endlang — translate the block's trimmed
// output (startTranslation / renderTranslation).
FN _translation_bd_lang
    ENTER
    mov x20, x1
    TLA x9, T_dir_tok
    ldr x19, [x9, #DT_ARGS]
    ldr x21, [x9, #DT_ALEN]
    mov x22, #0                     // block replacements
    cbz x19, 5f
    cbz x21, 1f
    ldrb w9, [x19]
    cmp w9, #91                     // '[': a block with replacements
    b.ne 1f
    bl _view_dir_args
    mov x1, #0
    bl _view_arg_arr
    mov x22, x0
    b 5f
1:  bl _tr_dir_argv
    cbz x1, 9f
    bl _translation_fn___
    bl _tr_echo_str
    b 9f
5:  TLA x9, T_lang_state
    str x22, [x9, #8]
    LA x0, l_lang
    mov x1, #4
    bl _view_cap_begin
9:  mov x0, x20
    bl _view_tok_next
    LEAVE

// @endlang — echo get(trim(captured), replacements)
FN _translation_bd_endlang
    ENTER
    mov x20, x1
    bl _view_cap_end
    cbz x0, 9f
    mov x0, x2
    mov x1, x3
    bl _translation_tr_trim
    TLA x9, T_lang_state
    ldr x2, [x9, #8]
    mov x3, #0
    mov x4, #0
    bl _translation_get
    bl _http_echo
9:  mov x0, x20
    bl _view_tok_next
    LEAVE

// @choice(key, number, replace, locale) — echo app('translator')->choice(...)
FN _translation_bd_choice
    ENTER
    mov x20, x1
    bl _tr_dir_argv
    bl _translation_fn_trans_choice
    bl _tr_echo_str
    mov x0, x20
    bl _view_tok_next
    LEAVE

