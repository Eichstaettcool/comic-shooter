# gates/gate-check.md — Abnahme-Gate (pro Story/Punkt)

Zweck: verhindert "fertig behauptet". Pro Punkt einmal ausfüllen, Beleg anhängen.

## Ablauf
1. **Story** aus `stories/backlog.md` (eine!).
2. Bauen, Debug-Logzeile setzen (`[MODUL][AKTION] … werte`).
3. Gate-Check ausfüllen (unten).
4. `scripts/verify.sh` laufen lassen (Import 0, Proben PASS).
5. Abnahme am **sichtbaren** Spiel + Handy.
6. Status + Handover-Card aktualisieren.

## Gate-Check-Formular
```
Story:            <U.. / Feature>
Kernregel:        wie messe ich "funktioniert"?  (Log-Marker / Messwert / Sicht)
Vorbedingung:     Handy v<..> installiert? gleiches WLAN? Host bind=<wlan-ip>?

Belege:
  [ ] Log-Zitat:        <"[MODUL][AKTION] …" mit Zahlen>
  [ ] Messwert:         <Probe/Simulation = PASS>
  [ ] Screenshot:       screenshots/<datei>.png  (sichtbar geprüft)
  [ ] verify.sh:        IMPORT=0, PROBE_KOLLISION=PASS, PROBE_MONSTER=PASS

Abnahme am echten Spiel:
  [ ] Bildschirm:       <was gesehen>
  [ ] Handy:            <was gesehen/gefühlt>

Ergebnis:  [BELEGT] / [UNBEST] / [KAPUTT] / [OFFEN]
```

## Netcode-Spezifika (rigor=full)
- NUR `[BELEGT]` mit Log-Zitat zählt. Verbindung: `[NET][IP] gewaehlt=<wlan>`,
  `[TRANSPORT][SRV] bind=<wlan>`, `[MP][SERVER] hello peer=… slot=…`.
- 1 echter Spieler: `figuren=[…]` nur der Handy-Slot, kein Slot 1.
- Eingabe: `[MP][SERVER] input slot=<s> move=(≠0)` und `tasten=1` bei Feuer.
- Kein Tod-/Neustart-Loop: `[KERN][NEUSTART]` darf NICHT wiederholt auftreten.

## Bekannte Fallen
- Bind-IP: muss WLAN sein, nicht VPN (`10.5.x`). 
- Doppel-Verbindung → 2 Slots; kein Host-Neustart während Handy verbunden.
- adb fällt aus → `adb reconnect`; USB-Freigabe am Handy.