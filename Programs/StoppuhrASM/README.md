# Stopuhr
Die Stopuhr besitzt drei Funktionalitäten.
- Init:     setzt den Zähler zurück.
- Running:  berechnet die aktuelle Zeit und zeigt diese auf den Display an.
- Hold:     die Zeit wurd angehalten und die aktuelle Zeit wird angezeigt.

# Hauptfunktionen
*(In folgenden sind die großen Hauptfunktionen beschreiben)*

# Unterfunktionen
*(In folgenden sind die Hilfsfunktionen aufgelistet und beschreiben)*

**modusAnzeige**
- Input=    r0: der String/Mudus der angezeigt werden soll.
Diese Funkiton zeigt den übergebenen Mudus Oben Mittig im Display an.
(Das Display speichert die Anzeige, diese Funktion gehört nicht in die Superloop)
```ASM
MODE2_TEXT	DCB		"RUNNING", 0
            ldr  r0,=MODE2_TEXT
		    bl	modusAnzeige
```

**zerlegeZahl**
- Input=    r0: Zahl/Konstante (0-99)
- Return    r1: Einer r0: Zehner
Diese Funkiton zerlegt die eingegebene Zahl in ihre Stellen.
z.B Input: 23 -> Return r0=2 r1=3
```java
public static int[] zerlege(int zahl) {
    int r0, r1;

    if (zahl >= 10) {
        r0 = zahl / 10;    // Zehnerstelle (Ganzzahl-Division)
        r1 = zahl - (r0*10);    // Einerstelle (Durch die Div im vorherigen schritt erhalten wir die Zehnerstelle, wenn wir diese wieder mal 10 rechnen bekommen wir einen Runden Zehner also 22->20 nun nehmen wir die eigendliche Zahl 22 und subtrahieren unseren runden Zehner um an die Einerstelle zu kommen 22-20=2)
        
    } else {
        r1 = zahl;   // Einerstelle = die Zahl selbst
        r0 = 0;      // Zehnerstelle = 0
    }

    return new int[]{r0, r1}; // [Zehnerstelle, Einerstelle]
}   
```

**readButtons**
- Input=    r0: zu lesenende Taster (Bit 0 = S5, Bit 1 = S6, Bit 2 = S7)
- Return=    r0: Tasterzustand (0 = Button Presst, 1 = Button not pressed)

Diese Methode kann nur 3 Buttons lesen.
Als Parameter muss übergeben werden welcher Button gelesen werden soll (Übergebe eine Bitmask keine Konstante).
Die Methode liest den aktuellen Button aus und gibt 0 zurück solte gedrückt sein oder 1 wen es nicht gedrückt ist. 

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
    
    return press;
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