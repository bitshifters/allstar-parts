; ============================================================================
; Library module BSS.
; ============================================================================
; Overall data alignment is up to the app.
.p2align 2
; ============================================================================

.if _DEBUG
debug_font_mode9_no_adr:
    .skip Debug_MaxGlyphs * 4*8
.endif

; ============================================================================

.if LibDivide_UseRecipTable
reciprocal_table_no_adr:
	.skip LibDivide_Reciprocal_TableSize*4
.endif

; ============================================================================

.if LibSqrt_MakeSqrtTable
sqrt_table_no_adr:
    .skip LibSqrt_Entries*4
.endif

; ============================================================================

.if LibSine_MakeSinusTable
sinus_table_no_adr:
    .skip LibSine_TableSize*4
.endif

; ============================================================================

math_var_buffer_no_adr:
    .skip MathVar_SIZE * MathVars_MAX
math_var_buffer_end_no_adr:

; ============================================================================

.if LibConfig_IncludeSpanGen
gen_code_pointers_no_adr:
	.skip	4*8*LibSpanGen_MaxSpan
.endif

; ============================================================================
; NB. Gen Code must be last!!
; ============================================================================

lib_code_gen_base_no_adr:
