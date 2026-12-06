# Primzahlen Sieb


## Aufgaben Analyse
Das Primzahlen-Sieb ist ein Erathosthenesescher Algorithmus.
Als Ausgangslage wird eine Auflistung aller Zahlen (in unseren Fall 1-1000) benötigt. 
Ziel ist es dabei bei der ersten Primzahl(2) zu starten und anschließend alle vielfachen (4,6,8,10...) zu berechnen und diese aus der Lister zu streichen. Nun wird das Nächste Feld/Zahl genommen, die noch nicht herrausgestrichen wurde. Das ist eine neue Primzahl. Auch für diese berechnen wir die Vielfachen (nächste Zahl wäre 3. Die Vielfachen sind 6,9,12...). Nun wiederholt sich der Vorgang. Zu Schluss stehen nur noch die Primzahlen und alle anderen wurden herrausgestrichen bzw. als ungültig markiert.


## Programm in Java
Das folgende ist das Java-Konzept hinter dem Rechenalgorithmus:
```java

boolean[] primzahlenTafel = new boolean[1001]; // Erstellen der Zahlen-Liste (alle Elemente sind False) False Bedeutet ist eine Primzahl.

public boolean[] primzahlenSieb(boolean[1001] arr){
    for(int i=2; i<32; i++)  //(index entspricht zugleich unserere Zahl in der Liste) sqrt(1000) = 32
    {
        if(arr[i] == False){   // Wenn Primzahl
            for(int j=i*i; j<1001; j+=i)  // Markiere die Vielfachen von der Primzahl
            {
                arr[j] = True;  // Alles was True ist ist keine Primzahl!
            }
        }
    }
    return arr;
}
```

Über den Algorithmus wurden nun im Sieb die entsprechenden Zahlen markiert (welches eine Primzahl ist oder nicht).
Im folgenden kommt das Java-Konzept für die auslesung der tatsächlichen Primzahlen. 
Die Primzahlen werden In einen extra Array gespeichert, welches man anschließend auslesen könnte.
*Zu übungszwecken wurde sich entschieden die speicherrung in einem extra Abschnit zu programmieren und nicht direkt in das vorherige Programm zu integrieren.*

```java

int[20] primzahlen = {};

public void auslese(boolean[1001] primzahlenTafel, int[20] primzahlen){
    int count = 0;  // Index vom Array Primzahlen
    for(int i=0; i<32; i++)
    {
        if(primzahlenTafel[i] == False) // Wen Primzahl
            primzahlen[count] = i;
            count = count + 1;
    }
}

```

## ASM Datentypen

- **primzahlenTafel**: dieses ist eine Richtige Variable. Die Adresse von dieser Variable ist dauerhaft in r6 geschriben. In r1 ist wiederrum der tatsächliche Inhalt mit einem Offset zu finden.

- **i,j**: die zwei Zählervariablen sind in r0 und r2 gespeichert

- **primzahlen**: dies ist ein Array wo die entsprechenden Primzahlen gespeichert werden. Die Adresse ligt dauerhaft in r5.
-**count**: Die count Variable entspricht ebenfalls r5. Dort ligt der Pointer zum Primzahlen-Array. Die Adresse wird immer stück für tück erhöt.
