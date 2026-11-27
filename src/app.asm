; ============================================================================
; App standard code.
; Hack as necessary per prod.
; ============================================================================

.equ TipsyScrollerOnVsync,      _DEMO_PART==_PART_DONUT ; <= makes RasterMan wobble
.equ TipsyTempHack,             (TipsyScrollerOnVsync && 0) ; FIXME: optimise or remove!

.equ RasterSplitLine,           56+90			; 56 lines from vsync to screen start

; ============================================================================


; ============================================================================
; App debug code.
; ============================================================================

.if _DEBUG
app_init_debug:
    str lr, [sp, #-4]!

    bl debug_init

    ; DEBUG_REGISTER_VAR debug_rm_key
    DEBUG_REGISTER_VAR_EX debug_frame_rate, debug_plot_addr_as_dec4
    DEBUG_REGISTER_VAR_EX vsync_delta, debug_plot_addr_as_dec4
    DEBUG_REGISTER_VAR music_pos
    DEBUG_REGISTER_VAR frame_counter
    .if _DEMO_PART==_PART_DONUT
;    DEBUG_REGISTER_VAR scene3d_stats_quads_plotted
    .endif
;    DEBUG_REGISTER_VAR music_pos
    DEBUG_REGISTER_VAR_EX debug_free_ram, debug_plot_addr_as_dec4
    .if _DEMO_PART==_PART_SPACE
;    DEBUG_REGISTER_VAR_EX uv_table_code_size, debug_plot_addr_as_dec4
    .endif

    DEBUG_REGISTER_KEY          RMKey_Space,      debug_toggle_main_loop_pause,  0
    DEBUG_REGISTER_KEY_WITH_VAR RMKey_A,          debug_set_byte_true,           debug_restart_flag
    DEBUG_REGISTER_KEY_WITH_VAR RMKey_S,          debug_set_byte_true,           debug_main_loop_step
    DEBUG_REGISTER_KEY_WITH_VAR RMKey_D,          debug_toggle_byte,             debug_show_info
    DEBUG_REGISTER_KEY_WITH_VAR RMKey_R,          debug_toggle_byte,             debug_show_rasters
    DEBUG_REGISTER_KEY          RMKey_ArrowRight, debug_skip_to_next_pattern,    0

;    DEBUG_REGISTER_VAR math_var_active_count
    ldr pc, [sp], #4
.endif

; ============================================================================
; App video code.
; ============================================================================

; R12=top of RAM used.
app_init_video:
    str lr, [sp, #-4]!

	; Set screen MODE & disable cursor
    swi OS_WriteI+22
    swi OS_WriteI+VideoConfig_VduMode
    swi OS_RemoveCursors

    ; Blank our palette for 
    ldr r0, black_palette_p
    bl palette_set_block
    
    .if !AppConfig_ReturnMainToCaller   ; assume caller handles this for us.
	; Set screen size for number of buffers
	MOV r0, #DynArea_Screen
	SWI OS_ReadDynamicArea
	MOV r0, #DynArea_Screen
	MOV r2, #Mode_Bytes * VideoConfig_ScreenBanks
    ; NB. This gets rounded up to page size = Total RAM / 128
    ;     So 3x40K MODE 9 buffers = 128K not 120K!
	SUBS r1, r2, r1
	SWI OS_ChangeDynamicArea
	MOV r0, #DynArea_Screen
	SWI OS_ReadDynamicArea
	CMP r1, r2
	ADRCC r0, error_noscreenmem
	SWICC OS_GenerateError
    .endif

	; Clear all screen buffers
    ldr r10, vidc_buffers_p
	mov r1, #1
.1:
	str r1, write_bank

	; CLS bank N
	mov r0, #OSByte_WriteVduBank
	swi OS_Byte
	SWI OS_WriteI + 12		; cls

    ; Void VIDC buffer for bank N.
    mov r0, #-1
    str r0, [r10, r1, lsl #6]            ; 64 bytes per bank

	add r1, r1, #1
	cmp r1, #VideoConfig_ScreenBanks
	ble .1

    ; Display prev bank.
    subs r1, r1, #1
    movle r1, #VideoConfig_ScreenBanks
    mov r0, #OSByte_WriteDisplayBank
    swi OS_Byte
    str r1, displayed_bank

    ; Get address of the displayed bank.
    bl get_screen_addr
    ldr r0, screen_addr
    str r0, init_screen_addr

    ; No flashing colours (FFS).
    mov r0, #9
    mov r1, #0
    swi OS_Byte


.if AppConfig_UseRasterMan
    bl rasters_init
.endif

    ldr pc, [sp], #4

; TODO: Junk this for non_DEBUG?
error_noscreenmem:
	.long 0
	.byte "Cannot allocate screen memory!"
	.p2align 2
	.long 0

black_palette_p:
    .long seq_palette_all_black

; ============================================================================
; App audio code.
; ============================================================================

music_mod_p:
	.long music_mod_no_adr		; 14

music_sample_speed:
    .long 0

; R12=top of RAM used.
app_init_audio:
    .if AppConfig_UseRasterMan
   	; Required to make QTM play nicely with RasterMan.
	mov r0, #4
	mov r1, #-1
	mov r2, #-1
	swi QTM_SoundControl
    .endif

    mov r0, #AudioConfig_SampleSpeed_Default
    str r0, music_sample_speed      ; to query on real hw because I paranoid.

	; Setup QTM for our needs.
	QTMSWI QTM_SetSampleSpeed


    mov r0, #1
    mov r1, #AudioConfig_StereoPos_Ch1
    QTMSWI QTM_Stereo

    mov r0, #2
    mov r1, #AudioConfig_StereoPos_Ch2
    QTMSWI QTM_Stereo

    mov r0, #3
    mov r1, #AudioConfig_StereoPos_Ch3
    QTMSWI QTM_Stereo

    mov r0, #4
    mov r1, #AudioConfig_StereoPos_Ch4
    QTMSWI QTM_Stereo

    mov r0, #0b0010
    .if SeqConfig_EnableLoop
    mov r1, #0b0000
    .else
    mov r1, #0b0010
    .endif
    QTMSWI QTM_MusicOptions

	; Load the music.
	mov r0, #0              ; load from address, don't copy to RMA.
    ldr r1, music_mod_p
	QTMSWI QTM_Load

    mov pc, lr


; ============================================================================
; App late initialisation for things that require access to the screen.
; ============================================================================

; R12=screen addr.
app_late_init:
    str lr, [sp, #-4]!

    ; Custom init for Donut.

    .if _DEMO_PART==_PART_DONUT
    ; Copy logo to static buffer.
    adr r0, app_logo_p
    ldmia r0, {r0-r3}
    mov r1, r3                  ; logical addr
    mov r2, r2, lsr #2          ; #words
    bl mem_copy_words

    .if TipsyTempHack
    ; Plot some text into the scroller buffer for now.
    bl tipsy_scroller_tick
    ldr r12, app_scroller_logical
    bl tipsy_scroller_draw
    .endif
    .endif

    .if TipsyScrollerOnVsync
    mov r0, #1
    str r0, app_ready
    .endif

    ;ldr r10, init_screen_addr
    ;bl text_pool_init

    ldr pc, [sp], #4
; TODO: Make this more generic or include in sequence?

.if _DEMO_PART==_PART_DONUT
app_logo_p:
    .long three_logo_no_adr  ; src ptr
    .long 0                 ; offset
    .long 56*Screen_Stride  ; length
    .long MEMC_PhysRam - TotalScreenSize + 192*Screen_Stride ; logical 

app_logo_phys:
    .long 192*Screen_Stride >> 4                             ; physical

app_scroller_phys:
    .long 248*Screen_Stride >> 4                             ; physical

app_scroller_logical:
    .long MEMC_PhysRam - TotalScreenSize + 248*Screen_Stride ; logical 
.endif

.if TipsyScrollerOnVsync
app_ready:
    .long 0

tipsy_r14_irq:
    .long 0
.endif

; ============================================================================
; App main loop.
; ============================================================================

; Always called, regardless of tick status (add if needed).
;app_pre_tick_frame:
;    mov pc, lr

; ============================================================================
; Interrupt handling.
; ============================================================================


; ============================================================================
; Code run at vsync.
; ============================================================================

app_vsync_code:

.if AppConfig_UseRasterMan
	STMDB sp!, {r0-r1,r11-r12,lr}
.endif

	; Update the vsync counter.
	ldr r0, vsync_count
	add r0, r0, #1
	str r0, vsync_count

	; Pending bank will now be displayed.
	ldr r1, pending_bank
	cmp r1, #0
	beq .2

    ; Set MEMC Vinit here if we're managing screen buffers manually.
    .if AppConfig_UseMemcBanks && _DEMO_PART!=_PART_DONUT
    adr r12, screen_addr_phys
    ldr r0, [r12, r1, lsl #2]       ; physical RAM address of pending bank
    mov r0, r0, lsl #2
    orr r0, r0, #MEMC_Vinit

    mov r11, pc                     ; Save processor mode.
    orr r12, r11, #ProcMode_Svc
    teqp r12, #0                    ; Set Supervisor mode.
    mov r0, r0
    str r0, [r0]                    ; Set MEMC register Vinit

    teqp r11, #0                    ; Restore previous processor mode.
    mov r0, r0
    .endif

    str r1, displayed_bank

	; Clear pending bank.
	mov r0, #0
	str r0, pending_bank

    ; Done pending bank.

    ; NB. May want to set palette for pending bank or every vsync.
    ; TODO: Sort out all this crap of conditionally assembled code.
    .if _DEMO_PART==_PART_DONUT
    .2:     ; always set palette for donut.
    .endif

.if !AppConfig_UseRasterMan || _DEMO_PART==_PART_DONUT
    mov r11, pc                     ; Save processor mode.
    orr r12, r11, #ProcMode_Svc
    teqp r12, #0                    ; Set Supervisor mode.
    mov r0, r0
    str r11, [sp, #-4]!

    .if _DEMO_PART==_PART_DONUT
    ; Custom screen split code for donut.

    ; Set Vinit to const logo addr.
    ldr r11, app_logo_phys
    mov r0, r11, lsl #2
    orr r0, r0, #MEMC_Vinit
    str r0, [r0]

    ; Set Vend to end of logo.
    ldr r0, app_scroller_phys
    sub r0, r0, #1
    mov r0, r0, lsl #2
    orr r0, r0, #MEMC_Vend
    str r0, [r0]

    ; Set Vstart to start of screen buffer.
    adr r12, screen_addr_phys
    ldr r1, displayed_bank
    ldr r0, [r12, r1, lsl #2]       ; physical RAM address of pending bank
    add r1, r0, r11                 ; size of donut area for future Vend

    mov r0, r0, lsl #2
    orr r0, r0, #MEMC_Vinit
    orr r0, r0, #MEMC_Vstart^MEMC_Vinit
    str r0, [r0]

    ; Inside donut space (line 128) set Vend to end of screen buffer.
    sub r0, r1, #1
    mov r0, r0, lsl #2
    orr r0, r0, #MEMC_Vend

    ldr r12, raster_table_memc_p
    str r0, [r12, #128*8]           ; line 128
    .endif

    ; Set palette for bank to be displayed.
	mov r11, #VIDC_Write
    ldr r12, vidc_buffers_p
    ldr r1, displayed_bank
    cmp r1, #0                      ; avoid idiocy but make this better.
    beq .11
    add r12, r12, r1, lsl #6        ; 64 bytes per bank.
    mov r1, #16
.1:
    ldr r0, [r12], #4
    cmp r0, #-1
    beq .11
    str r0, [r11]                   ; VIDC_Write
    subs r1, r1, #1
    bne .1
.11:
    ldr r11, [sp], #4

    teqp r11, #0                    ; Restore previous processor mode.
    mov r0, r0
.endif

    .if _DEMO_PART!=_PART_DONUT
    .2:     ; only set palette for a new frame otherwise.
    .endif

    .if TipsyScrollerOnVsync && !TipsyTempHack
    ; Do scrolltext?!
    ldr r0, app_ready
    cmp r0, #0
    beq .4

    ; Switch to SVC mode with IRQs enabled.
    str r14, tipsy_r14_irq
	TEQP PC,#FIQ_Disable | ProcMode_Svc
    mov r0, r0

    stmfd sp!, {r0-r12,lr}
    bl tipsy_scroller_tick
    ; Write scroller to static buffer.
    ldr r12, app_scroller_logical
    bl tipsy_scroller_draw_fast
    ldmfd sp!, {r0-r12,lr}

	TEQP PC,#IRQ_Disable | FIQ_Disable | ProcMode_IRQ
    mov r0, r0
    ldr r14, tipsy_r14_irq
    .4:
    .endif

.if !AppConfig_UseRasterMan
.3:
    b exitVs
.else
.3:
    ; Correct exit for RasterMan vsync callback.
	LDMIA sp!, {r0-r1,r11-r12,lr}
    SUBS PC,R14,#4
.endif

; R0=src ptr
; R1=dst offset
; R2=bytes
app_copy_to_screen:
    ldr r3, screen_addr
    add r1, r3, r1
    mov r2, r2, lsr #2          ; #words
    b mem_copy_words

; ============================================================================
; FX code modules.
; ============================================================================


.if _DEMO_PART==_PART_DONUT
    .include "src/fx/scene-3d.asm"
    .if AppConfig_UseRasterMan
    .include "src/rasters-donut.asm"
    .endif
.endif
 
.if TipsyScrollerOnVsync
.include "src/fx/tipsy-scroller.asm"
.endif

.if _DEMO_PART==_PART_SPACE
.include "src/fx/rotate.asm"
.include "src/fx/uv-table.asm"
.include "src/fx/lut-scroller.asm"
.endif

; ============================================================================
; Additional library code modules used by the FX sequence.
; ============================================================================

.include "lib/palette.asm"
.include "lib/screen.asm"
.if _DEMO_PART==_PART_DONUT
.include "lib/mesh.asm"
.endif
.if _DEMO_PART==_PART_SPACE
.include "lib/lz4-decode.asm"
.endif

; ============================================================================
; ArchieKlang generated code.
; ============================================================================

