# stories/story-template.md — Story-Format

```
## <ID> <Kurztitel>            Status: [OFFEN]/[BELEGT]/[UNBEST]/[KAPUTT]/[BLOCK]

Symptom (Nutzer-Zitat):  „…"
Reproduktion:            wie man es sieht/hervorruft
Kernregel (messbar):     z.B. „Spieler bewegt sich: input move != (0,0) über 5 s"
Beleg-Ziel:              [Log-Marker] / Messwert / screenshots/<datei>.png
Verdacht/Ursache:        (falls bekannt)
Nächster Schritt:        genau EIN konkreter Schritt
Abhängigkeiten:          andere Storys / Blocker
```

Regeln:
- Eine Story pro Runde. Nicht mehrere gleichzeitig.
- `[BELEGT]` erst mit Griff (Log/Messwert/Screenshot am sichtbaren Spiel).
- Netcode/Couch = rigor **full** → nur `[BELEGT]` zählt.