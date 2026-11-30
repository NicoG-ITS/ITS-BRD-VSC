;***********************************************
;* Variablen Initialisierung des Programms *
;************************************************
	AREA MyData, DATA, align = 2

;primzahlenTafel FILL 1001,0,1	; Erstelle Sieb mit nur Nullen
primzahlenTafel SPACE 1001      ; erstelle Sieb mit nur Nullen

;***********************************************
;* Beginn des Programms *
;************************************************
    AREA |.text|, CODE, READONLY, ALIGN = 3

                EXPORT main
                EXTERN initITSboard
main            PROC
                bl    initITSboard                 ; HW Initialisieren

        ldr r6,=primzahlenTafel

for_1   mov r0,#2        ; r0 entspricht i=2
until_1 cmp r0,#32
        blo doFor_1     ; Sptingt in Schleife wenn r0 < 32
        b   endFor_1

doFor_1
if_1   ldrb r1,[r6,r0]    ;lade nächstes Feld von Tafel
        tst r1,#1         ; testet ob r1 und 1 = 1 ist
        beq then_1        ; Springt nur wenn r1 "0/False" ist
        b   endIf_1
then_1
for_2  mul r2, r0,r0   ; r2 entspricht int j = i*i
until_2 cmp r2,#0x3E9    ; in hex (1001 in dezimal)
        blo doFor_2     ; Springt in schleife wenn r2 < 1001 ist
        b endFor_2
doFor_2 mov r3,#1       ; in str-Befehl kann keine konstante an erster stelle stehen deswegen wird sie erst in register geladen.
        strb r3,[r6,r2]

step_2  add r2,r2,r0    ; Erhöhe Index
        b until_2
endFor_2 

endIf_1 

step_1  add r0,r0,#1    ; Erhöhe Index
        b until_1
endFor_1 


forever         b   forever                         ; Erstellt eine Endlosschleife, die das Programm am Ende hält.
                ENDP
                END