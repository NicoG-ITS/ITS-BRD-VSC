;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Franz Korf	
;* Version            : V1.0
;* Date               : 11.05.2022
;* Description        : Rahmen zur Loesung von GTP Woche 7-9 (Stoppuhr).
;
;*******************************************************************************

; Define address of selected GPIO and Timer registers
PERIPH_BASE     	equ	0x40000000                 ;Peripheral base address
AHB1PERIPH_BASE 	equ	(PERIPH_BASE + 0x00020000)
APB1PERIPH_BASE     equ PERIPH_BASE

GPIOD_BASE			equ	(AHB1PERIPH_BASE + 0x0C00)
GPIOF_BASE			equ	(AHB1PERIPH_BASE + 0x1400)
TIM2_BASE           equ (APB1PERIPH_BASE + 0x0000)
	
GPIO_F_PIN        	equ	(GPIOF_BASE + 0x10)

GPIO_D_PIN			equ	(GPIOD_BASE + 0x10)
GPIO_D_SET			equ (GPIOD_BASE + 0x18)
GPIO_D_CLR			equ	(GPIOD_BASE + 0x1A)
	
TIMER				equ (TIM2_BASE + 0x24)   ; CNT : current time stamp (32 bit),  resolution
TIM2_PSC			equ (TIM2_BASE + 0x28)   ; Prescaler  resolution
TIM2_ERG			equ (TIM2_BASE + 0x14)   ; 16 Bit register, Bit 0 : 1 Restart Timer


    EXTERN initITSboard
    EXTERN GUI_init
	EXTERN TP_Init
	EXTERN initTimer
	EXTERN lcdSetFont
	EXTERN lcdGotoXY      		; TFT goto x y function
	EXTERN lcdPrintS			; TFT output function	
    EXTERN lcdPrintC            ; TFT output one character		
	EXTERN Delay				; Delay (ms) function

	; Unsere Funktionen

;********************************************
; Data section, aligned on 4-byte boundery
;********************************************
	AREA MyData, DATA, align = 2

DEFAULT_BRIGHTNESS	DCW     800
MY_TEXT				DCB		"00:00:00", 0
MODE1_TEXT				DCB		"HOLD", 0
seconds				DCD		5, 0
minutes				DCD		0
hours				DCD		0
running				DCD		0				; Um den Zustand nachher zu ermitteln

; Erstellung eines Stackbereiches
stack		SPACE	0x400
stackEnd

;********************************************
; Code section, aligned on 8-byte boundery
;********************************************
	AREA |.text|, CODE, READONLY, ALIGN = 3


;--------------------------------------------
; main subroutine
;--------------------------------------------
	EXPORT main [CODE]
	
main	PROC

		; Initialisierung der HW
		BL		initITSboard
		ldr   	r1, =DEFAULT_BRIGHTNESS
		ldrh 	r0, [r1]
		bl   	GUI_init
		bl  	initTimer
		ldr 	R1,=TIM2_PSC   			; Set pre scaler such that 1 timer tick represents 10 us
		mov 	R0,#(90*10-1) 
		strh	R0,[R1]
		ldr 	R1,=TIM2_ERG   			; Restart timer	
		mov		R0,#0x01
		strh	R0,[R1]					; Set UG Bit
		MOV 	R0, #24
		bl  	lcdSetFont

		; Ihre Initialisierung

		; Simple test code
		mov		R0,#10
		mov 	R1,#6
		bl		lcdGotoXY

		LDR 	R0,=MY_TEXT
		BL  	lcdPrintS

		mov		R0,#12
		mov 	R1,#1
		bl		lcdGotoXY
		LDR		R0,=MODE1_TEXT
		BL		lcdPrintS			;PrintS für Strings und PrintC für Char

		
loop
	; Das ist nur zum testen kann gelöscht werden
		mov		r0, #1				; S6 (Kommentar: 0 = S5, 1 = S6, 2 = S7)
		bl		readButton			; Rückgabe in r1: 0 = gedrückt, 1 = nicht gedrückt

		cmp		r1, #0				; r1 == 0 -> Z = 1 (eq)
		moveq	r1, #1				; Button gedrückt -> LED an
		movne	r1, #0				; Button nicht gedrückt -> LED aus
		mov		r0, #4				; LED 5 (Bit 4)
		bl		setLED
		b		loop
		ALIGN

		
		

; Schaltet LEDs an oder aus
; Eingabe Parameter: r0 = LED (0-7), r1 = 1 LED an, r1 = 0 LED aus
setLED		 PROC
	push {r2,r3,r4,lr}
	ldr		r2,=GPIO_D_PIN
	ldrh	r2,[R2]

	mov r3, #1
	mov r4, r3, lsl r0	; für LED Maske erstellen

	cmp		r1,#0	; Soll LED an oder aus sein
	beq		then_clear_led
	bne		then_set_led

then_clear_led
		ldr r3,=GPIO_D_CLR
		str r4, [r3]
		b end_Led
then_set_led
		ldr r3,=GPIO_D_SET
		str r4, [r3]
end_Led	

	pop {r2,r3,r4,pc}
	ENDP


; Liest die Taster S5-S7
; Eingabe Parameter: R0 = zu lesenende Taster (0 = S5, 1 = S6, 2 = S7)
; Return Parameter:  R1 = Tasterzustand (0 = Button pressed, 1 = Button not pressed)
readButton PROC
		push	{r2, r3, lr}
		ldr		r3, =GPIO_F_PIN
		ldrh	r3, [r3]

		mov		r1, #1				; default: (Return) Button not pressed

; Welcher Button soll gelesen werden
if_button
		cmp		r0, #0
		beq		then_read_button_5	; Wenn r0 = 0, dann S5 lesen
		cmp		r0, #1
		beq		then_read_button_6	; Wenn r0 = 1, dann S6 lesen
		b		then_read_button_7	; Sonst S7 lesen

then_read_button_5
		ands	r2, r3, #0x20		; S5 ist Bit 5
		beq		button_pressed
		b		endif_button_pressed

then_read_button_6
		ands	r2, r3, #0x40		; S6 ist Bit 6
		beq		button_pressed
		b		endif_button_pressed

then_read_button_7
		ands	r2, r3, #0x80		; S7 ist Bit 7
		beq		button_pressed

button_pressed
		mov		r1, #0				; (Return) Button pressed

endif_button_pressed
		pop		{r2, r3, pc}
		ENDP
		END
