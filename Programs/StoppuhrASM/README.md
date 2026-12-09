# Stopuhr
Die Stopuhr besitzt drei Funktionalitäten.
- Init:     setzt den Zähler zurück.
- Running:  berechnet die aktuelle Zeit und zeigt diese auf den Display an.
- Hold:     die Zeit wurd angehalten und die aktuelle Zeit wird angezeigt.

# Hauptfunktionen
*(In folgenden sind die großen Hauptfunktionen beschreiben)*

# Unterfunktionen
*(In folgenden sind die Hilfsfunktionen aufgelistet und beschreiben)*

**readButtons**
- Input=    r0: zu lesenende Taster (Bit 0 = S5, Bit 1 = S6, Bit 2 = S7)
- Return=    r0: Tasterzustand (0 = Button Presst, 1 = Button not pressed)

```java

public int readButtons(int b)
{
    int press = 1;
    if(b == 0)  // Button S5
         press = 0; // Wenn button gedrückt
    else if(b == 1) // Button S6
        press = 0;  // Wenn button gedrückt
    else    // Button S7
        press = 0;  // Wenn button gedrückt
}

```

**setLED**
- Input: r0: Welche LED soll angehen übergebe eine Konstante(wir starten bei 0)
         r1: übergebe eine #0 für LED aus und #1 für led an.

Methode prüft ob du LED an oder aus machen möchtest.
Anschließend wird über ein Bitschift die entsprechende Maske erstellt.Je nach auswahl wird zum Schluss die LED an oder aus geschaltet.
Beispiel Code zum ansprechen der Fuktion:
```ASM
        mov r0, #2 ; LED: D10
		mov r1, #1 ;LED an
		bl setLED
```