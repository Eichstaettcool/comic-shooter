# gates/definitions.md — Definition of Done + Status-Legende (verbindlich)

## Status-Legende (überall gleich: COUCH_GATE, Backlog, Handover)
- `[BELEGT]`  behoben, mit prüfbarem Griff (Log-Zitat / Messwert / Screenshot).
- `[UNBEST]`  Code geändert, aber am echten Spiel/Handy NICHT bestätigt.
- `[OFFEN]`   nicht behoben / Ursache unklar.
- `[KAPUTT]`  reproduzierbar defekt.
- `[BLOCK]`   blockiert (Gerät/Netz fehlt) — klar benennen, nächster Punkt weiter.

## Definition of Done — ein Punkt ist fertig, wenn
1. Ein **Prüfgriff** existiert: Log-Zeile mit Zahl, Messwert (Probe/Simulation) **oder**
   Screenshot am **sichtbaren** Spiel (nicht headless).
2. `[BELEGT]` gesetzt mit Verweis auf den Beleg.
3. `scripts/verify.sh` ohne neue Fehler läuft (Import 0, Proben PASS).
4. **Abnahme am echten Spiel** (Bildschirm + Handy), nicht nur isoliert.

## Rigor (aus project.yaml)
- `netcode` + `couch` = **full**: nur `[BELEGT]` zählt; `testing.strict.network=block`.
- Andere Bereiche dürfen `[UNBEST]` bleiben, müssen aber so markiert sein.

## Verboten (Lehren aus dem letzten Durchgang)
- „0 SCRIPT ERROR" als Erfolg verkaufen, wenn das Spiel nicht spielbar ist.
- Mehrere Baustellen gleichzeitig patchen.
- `[x]` ohne Beleg.
- Blind große Features (Wasser/Lobby-Sync) ohne Bewegungstest einbauen.