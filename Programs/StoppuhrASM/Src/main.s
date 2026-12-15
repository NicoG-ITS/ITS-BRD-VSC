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
uhr					DCB		"00:00:00", 0
MODE1_TEXT			DCB		"INIT", 0
MODE2_TEXT			DCB		"RUNNING", 0
MODE3_TEXT			DCB		"HOLD", 0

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
		;mov		R0,#10
		;mov 	R1,#6
		;bl		lcdGotoXY

		;LDR 	R0,=MY_TEXT
		;BL  	lcdPrintS

		;mov		R0,#12
		;mov 	R1,#1
		;bl		lcdGotoXY
		;LDR		R0,=MODE1_TEXT
		;BL		lcdPrintS			;PrintS für Strings und PrintC für Char
		

		
loop
	; Das ist nur zum testen kann gelöscht werden
	;	mov		r0, #1				; S6 (Kommentar: 0 = S5, 1 = S6, 2 = S7)
	;	bl		readButton			; Rückgabe in r1: 0 = gedrückt, 1 = nicht gedrückt

	;	cmp		r1, #0				; r1 == 0 -> Z = 1 (eq)
	;	moveq	r1, #1				; Button gedrückt -> LED an
	;	movne	r1, #0				; Button nicht gedrückt -> LED aus
	;	mov		r0, #4				; LED 5 (Bit 4)
	;	bl		setLED


	mov	r0, #9				; Minuten
	mov	r1, #5				; Sekunden
	mov	r2, #77				; Millisekunden
	bl	zeitAnzeige

	b	loop
		ALIGN

; Mudus-Anzeige für die Stoppuhr
; Funktion zeigt den aktuellen Modus auf dem Display an
; Parameter: R0 = anzuzeigender String (zb =MODE1_TEXT)
modusAnzeige PROC
		push {r4,lr}
		mov r4, r0			; Modus-Name (temporär speichern)

		; Setze den Curser Oben in die Mitte
		mov		r0,#10		;X-Position
		mov 	r1,#1		;Y-Position
		bl		lcdGotoXY	;Setze Curser

		; Schreibe Text auf das Display
		mov		r0, r4
		BL		lcdPrintS

		pop {r4,pc}
	ENDP

		
; Zeitanzeige für die Stoppuhr
; Funktion zeigt die aktuelle Zeit auf dem Display an
; Parameter: R0 = Minuten, R1 = Sekunden, R2 = Millisekunden
zeitAnzeige PROC
		push {r4-r8,lr}
		mov		r4, r0			; Minuten (temporär speichern)
		mov		r5, r1			; Sekunden (temporär speichern)
		mov		r6, r2			; Millisekunden (temporär speichern)

		; Erstelle die Anzeige der Zeit (Format 00:00:00)
		; Speichere die Ziffern für Min,Sec oder Mill
		; Zerteilt die Zahl (z.B. Sec) und speichert die einzelnd in den String (z.B. 12:00:00)
		ldr		r7,=uhr
		mov		r8, #'0'

		mov		r0, r4				; Minuten
		bl		zerlegeZahl
		add	 	r0,r0,r8			; ASCII Wert der Zehnerstelle
		add	 	r1,r1,r8			; ASCII Wert der Einerstelle (z.B. 2 + '0' = '2')
		strb	r0,[r7],#1			; Die Zehnerstelle
		strb	r1,[r7],#2			; Die Einerstelle, Stringe 2 Adressen damit bein machsten durchlauf nicht der Doppelpunkt kommt (Format 00:00:00)

		mov		r0, r5				; Sekunden
		bl		zerlegeZahl
		add	 	r0,r0,r8			; ASCII Wert der Zehnerstelle
		add	 	r1,r1,r8			; ASCII Wert der Einerstelle
		strb	r0,[r7],#1			; Die Zehnerstelle
		strb	r1,[r7],#2			; Die Einerstelle, Stringe 2 Adressen damit bein machsten durchlauf nicht der Doppelpunkt kommt (Format 00:00:00)

		mov		r0, r6				; Millisekunden
		bl		zerlegeZahl
		add	 	r0,r0,r8			; ASCII Wert der Zehnerstelle
		add	 	r1,r1,r8			; ASCII Wert der Einerstelle
		strb	r0,[r7],#1			; Die Zehnerstelle
		strb	r1,[r7]			; Die Einerstelle


		; Setze Curser
		mov		R0,#10
		mov 	R1,#6
		bl		lcdGotoXY
		;Schreibe die Zeit auf das Display
		LDR		R0,=uhr
		BL		lcdPrintS			


		pop {r4-r8,pc}
	ENDP

; Zerlegt die Zahl die übergeben wird und gibt die Stellen einzelnd zurück 
; Funktion zeigt die aktuelle Zeit auf dem Display an
; Parameter: R0 = Zahl (0-99)
; Return; R0 = Zehnerstelle, R1 = Einerstelle
zerlegeZahl PROC
		push {r4,lr}

		mov r4, r0			; Zahl (temporär speichern)

if_zerlege
		cmp r4, #10			; Ist die Zahl kleiner als 10?
		blo	then_zerlege 	; Kleiner als
		bhs else_zerlege	; Größer oder gleich als
then_zerlege
		mov r1, r4			; (Einerstelle) Wenn kleiner als 10, dann ist die Einerstelle die Zahl selbst
		mov r0, #0			; (Zehnerstelle) Wenn kleiner als 10, dann ist die Zehnerstelle 0
		b end_zerlege
else_zerlege
		mov r3, #10
		udiv r0, r4, r3		; Berechne Zehnerstelle (z.B. 23 / 10 = 2; Sollte es Rest geben wurd er weggeworfen)
		mls r1, r0, r3, r4		; Berechne Einerstelle (z.B.r1 = (2 * 10)-23 = 3)
end_zerlege

		pop {r4,pc}
	ENDP



; Schaltet LEDs an oder aus
; Eingabe Parameter: r0 = LED (0-7), r1 = 1 LED an, r1 = 0 LED aus
setLED		 PROC
	push {r2,r3,r4,lr}

	mov r3, #1
	mov r4, r3, lsl r0	; für LED Maske erstellen

if_led
	cmp		r1,#0	; Soll LED an oder aus sein
	beq		then_clear_led
	bne		else_set_led

then_clear_led
		ldr r3,=GPIO_D_CLR
		str r4, [r3]
		b end_Led
else_set_led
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
