# Primzahlen Sieb


## Aufgaben Analyse
Das Primzahlen-Sieb ist ein Erathosthenesescher Algorithmus.
Als Ausgangslage wird eine Auflistung aller Zahlen (in unseren Fall 1-1000) benötigt. 
Ziel ist es dabei bei der ersten Primzahl(2) zu starten und anschließend alle vielfachen (4,6,8,10...) zu berechnen und diese aus der Lister zu streichen. Nun wird das Nächste Feld/Zahl genommen, die noch nicht herrausgestrichen wurde. Das ist eine neue Primzahl. Auch für diese berechnen wir die Vielfachen (nächste Zahl wäre 3. Die Vielfachen sind 6,9,12...). Nun wiederholt sich der Vorgang. Zu Schluss stehen nur noch die Primzahlen und alle anderen wurden herrausgestrichen bzw. als ungültig markiert.


## Programm in Java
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

## ASM Datentypen

- **primzahlenTafel**: dieses ist eine Richtige Variable. Die Adresse von dieser Variable ist dauerhaft in r6 geschriben. In r1 ist wiederrum der tatsächliche Inhalt mit einem Offset zu finden.

- **i,j**: die zwei Zählervariablen sind in r0 und r2 gespeichert
