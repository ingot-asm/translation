# ============================================================================
#  Translation's Blade directives — the Translation/View bridge: @lang …
#  @endlang, @choice (registered in registry.s here). Uses Translation
#  (_translation_fn___, _translation_fn_trans_choice, _translation_get, _translation_tr_trim) and the View directive
#  API (_view_dir_args, _view_arg_arr, _view_cap_begin/_end, _view_tok_next; include/view.inc).
# ============================================================================
.include "ingot.inc"
.include "view.inc"

SECTION_CSTRING
l_lang:      .asciz "lang"

SECTION_TEXT
.p2align 4

# ---------------------------------------------------------------------------
#  directives: cursor handler(at, end), _dir_tok parsed
# ---------------------------------------------------------------------------
# (argv, argc) _tr_dir_argv() — the directive's arguments as value slots
#   rbx ARR*, r12 count
_tr_dir_argv:
    ENTER
    call _view_dir_args
    test rax, rax
    jz 8f
    mov rbx, rax
    mov r12, qword ptr [rbx + ARR_COUNT]
    test r12, r12
    jz 8f
    imul rdi, r12, SLOT_SIZE
    call _core_arena_alloc
    test rax, rax
    jz 8f
    mov r9, qword ptr [rbx + ARR_ENTRIES]
    add r9, ENT_VAL
    mov r10, rax
    mov r11, r12
1:  mov rcx, qword ptr [r9]
    mov qword ptr [r10], rcx
    mov rcx, qword ptr [r9 + 8]
    mov qword ptr [r10 + 8], rcx
    mov rcx, qword ptr [r9 + 16]
    mov qword ptr [r10 + 16], rcx
    add r9, ENT_SIZE
    add r10, SLOT_SIZE
    dec r11
    jnz 1b
    mov rdx, r12
    LEAVE
8:  xor eax, eax
    xor edx, edx
    LEAVE

# void _tr_echo_str(t, a, b) — echo a V_STR result unescaped (leaf tail)
_tr_echo_str:
    cmp rdi, V_STR
    jne 1f
    mov rdi, rsi
    mov rsi, rdx
    jmp _http_echo
1:  ret

# @lang(key, replace, locale) — echo app('translator')->get(...), unescaped.
# @lang / @lang([replacements]) ... @endlang — translate the block's trimmed
# output (startTranslation / renderTranslation).
#   rbx args, r12 end, r13 args length, r14 block replacements
FN _translation_bd_lang
    ENTER
    mov r12, rsi
    TLA rax, T_dir_tok
    mov rbx, qword ptr [rax + DT_ARGS]
    mov r13, qword ptr [rax + DT_ALEN]
    xor r14d, r14d                  # block replacements
    test rbx, rbx
    jz 5f
    test r13, r13
    jz 1f
    cmp byte ptr [rbx], 91          # '[': a block with replacements
    jne 1f
    call _view_dir_args
    mov rdi, rax
    xor esi, esi
    call _view_arg_arr
    mov r14, rax
    jmp 5f
1:  call _tr_dir_argv
    test rdx, rdx
    jz 9f
    mov rdi, rax
    mov rsi, rdx
    call _translation_fn___
    mov rdi, rax
    mov rsi, rdx
    mov rdx, rcx
    call _tr_echo_str
    jmp 9f
5:  mov qword ptr fs:[T_lang_state + 8], r14
    LA rdi, l_lang
    mov esi, 4
    call _view_cap_begin
9:  mov rdi, r12
    call _view_tok_next
    LEAVE

# @endlang — echo get(trim(captured), replacements)
FN _translation_bd_endlang
    ENTER
    mov r12, rsi
    call _view_cap_end
    test rax, rax
    jz 9f
    mov rdi, rcx
    mov rsi, r8
    call _translation_tr_trim
    mov rdi, rax
    mov rsi, rdx
    mov rdx, qword ptr fs:[T_lang_state + 8]
    xor ecx, ecx
    xor r8d, r8d
    call _translation_get
    mov rdi, rax
    mov rsi, rdx
    call _http_echo
9:  mov rdi, r12
    call _view_tok_next
    LEAVE

# @choice(key, number, replace, locale) — echo app('translator')->choice(...)
FN _translation_bd_choice
    ENTER
    mov r12, rsi
    call _tr_dir_argv
    mov rdi, rax
    mov rsi, rdx
    call _translation_fn_trans_choice
    mov rdi, rax
    mov rsi, rdx
    mov rdx, rcx
    call _tr_echo_str
    mov rdi, r12
    call _view_tok_next
    LEAVE

