;***********************************************
;* Variablen Initialisierung des Programms *
;************************************************
	AREA MyData, DATA, align = 2

;primzahlenTafel FILL 1001,0,1	; Erstelle Sieb mit nur Nullen

primzahlenTafel SPACE 1001      ; erstelle Sieb mit nur Nullen
                ALIGN 2
primzahlen SPACE 800           ; erstelle Array für Primzahlen

;***********************************************
;* Beginn des Programms *
;************************************************
    AREA |.text|, CODE, READONLY, ALIGN = 3

                EXPORT main
                EXTERN initITSboard
main            PROC
                bl    initITSboard                 ; HW Initialisieren

        ldr r6,=primzahlenTafel

;************ Primzahlen berechnen mit Sieb des Eratosthenes ************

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
until_2 cmp r2,#0x3E8    ; in hex (1000 in dezimal)
        bls doFor_2     ; Springt in schleife wenn r2 <= 1000 ist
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

;************ Primzahlen auslesen und abspeichern ************

        ldr r5,=primzahlen

for_3   mov r1,#2        ; r1 entspricht i=2
until_3 cmp r1,#0x3E8
        bls doFor_3     ; Springt in Schleife wenn r1 < 1000
        b   endFor_3

doFor_3
if_3    ldrb r2,[r6,r1]    ;lade nächstes Feld von Tafel
        tst r2,#1         ; testet ob r2 und 1 = 1 ist
        beq then_3        ; Springt nur wenn r2 "0/False" ist (und es somit eine Primzahl ist)
        b   endIf_3

then_3
        str r1,[r5]     ; speichere Primzahl in Array
        add r5,r5,#4     ; erhöhe Zeiger auf nächstes Array-Feld

endIf_3
step_3  add r1,r1,#1    ; Erhöhe Index
        b until_3
endFor_3 

forever         b   forever                         ; Erstellt eine Endlosschleife, die das Programm am Ende hält.
                ENDP
                END