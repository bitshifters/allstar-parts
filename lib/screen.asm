; ============================================================================
; Screen routines, clear, copy, etc.
; ============================================================================

.if 1
screen_cls_from_line:
    mov r0, #Cls_FirstLine
    add r12, r12, r0, lsl #7
    add r12, r12, r0, lsl #5
    .if Screen_Mode != 9
    .err "Expected Screen_Mode to be 12!"
    .endif
.endif

; R12 = screen address
; trashes r0-r9
screen_cls:
    mov r0, #0

; TODO: Make unrolled cls fn from code at init. (Actually Shrinkler works better!)
; R0 = word to fill screen.
screen_cls_with_word:
	mov r1, r0
	mov r2, r0
	mov r3, r0
	mov r4, r0
	mov r5, r0
	mov r6, r0
	mov r7, r0
	mov r8, r0
	mov r9, r0
	mov r10, r0
	mov r11, r0
    .rept Cls_Bytes / 48
	stmia r12!, {r0-r11}
    .endr
    .if Cls_Bytes-48*(Cls_Bytes/48)==32
	stmia r12!, {r0-r7}
    .endif
    .if Cls_Bytes-48*(Cls_Bytes/48)==16
	stmia r12!, {r0-r3}
    .endif
	mov pc, lr

