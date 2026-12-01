# AUDIT_BELEGE_198 — Beleg-Pruefung der Couch-Dokumentation

Stand: 28.11.2026. Geprueft gegen die Logs in `logs_b18812/` (neu gezaehlt mit grep, nicht aus den Doku-Texten uebernommen).
Pruefkriterium ist ausschliesslich: **existiert ein Beleg** — nicht, ob ein Fix gut, richtig oder spielbar ist.
Urteile: **BELEGT** = Zitat/Messwert/Screenshot vorhanden und stimmt · **UNBELEGT** = kein Artefakt im Repo · **FALSCH** = Artefakt vorhanden, Aussage stimmt nicht.

## 1) Behauptungstabelle

| # | Behauptung | Quelldatei | Beleg (Log-Zitat mit Zeile / Messwert / Screenshot) | Urteil |
|---|---|---|---|---|
| 1 | Die OVER-Karte klebt im laufenden Run: Vollbild „RUNDE VORBEI" bei gleichzeitig `hp=5/5` und `RUNDE 0` | SPEC_B196_7 Z.11-14, BUGLISTE B196-7 | `logs_b18812/final_handy_c.png` (259304 B), Sichtpruefung: HUD „5/5", „RUNDE 0", „SCORE 0", darueber Vollbild „RUNDE VORBEI / Alle sind gefallen. / NEUE RUNDE"; Joystick und Feuer-Button nicht sichtbar | BELEGT |
| 2 | Im selben Handy-Zustand meldet das HUD `snaps/s=20` (`adb logcat` 16:26:25–27) | SPEC_B196_7 Z.13-14, BUGLISTE B196-7 | Kein logcat-File zu diesen Zeitstempeln im Repo; der Screenshot zeigt `FPS 59`, nicht `snaps/s` | UNBELEGT |
| 3 | `geraet_final_srv.log` Z.1405/1406: `[KERN][NEUSTART] anfrage slot=2` / `grund=handy quelle=handy sitze=[2] runde=1` | SPEC_B196_7 Z.18-19, BUGLISTE B196-7 | `geraet_final_srv.log:1405` und `:1406` wortgleich; weitere Paare auf Z.2164/2165 und Z.2477/2478 | BELEGT |
| 4 | `geraet_final_srv.log`: `[KERN][OVER]=1`, `[KERN][SOLO][ENDE]=1` | SPEC_B196_7 Z.21 | `grep -c`: `[KERN][OVER]`=**2**, `[KERN][SOLO][ENDE]`=**2**, `[KERN][NEUSTART]`-Zeilen=**24** | FALSCH |
| 5 | `geraet_final_srv.log`: „input slot=2 move=(0.00,0.00) tasten=0 (durchgehend)" | SPEC_B196_7 Z.20, BUGLISTE B196-7 | 124 Input-Zeilen, davon **38 mit move≠0** und **8 mit `tasten=1`**, 16x `[MP][FEUER]`; z.B. `geraet_final_srv.log:938 [MP][SERVER] input slot=2 move=(0.81,0.59) tasten=1 n=1800` | FALSCH |
| 6 | `geraet_host_v196.log`: „23x `[KERN][SOLO][REVIVE]`" | BUGLISTE B196-2, COUCH_GATE Z.13, HANDOVER_GERAET Z.17 | `grep -c "[KERN][SOLO][REVIVE]" geraet_host_v196.log` = **118** | FALSCH |
| 7 | `geraet_host_v196.log`: „46 `[LAN][DEATH]`-Zeilen" | BUGLISTE B196-2 | `grep -c "[SOLO/1][DEATH]"` = **118** Todesfaelle (118 Revives, 1:1) | FALSCH |
| 8 | Tod im ~7,5-s-Takt, Stichprobe 482.38 → 490.83 → 498.30 → 505.83 → 513.31 | BUGLISTE B196-2, COUCH_GATE Z.15 | `geraet_host_v196.log:2385/2426/2464/2500/2539` exakt diese fuenf Zeitstempel (Abstaende 8.45/7.47/7.53/7.48 s) | BELEGT |
| 9 | Screenshot `logs_b18812/geraet_sichtbar_v196.png` zeigt das sichtbare Spiel ohne OVER-Overlay | COUCH_GATE Z.13-14, HANDOVER_GERAET Z.18-19 | Datei existiert nirgends im Repo (`find . -name "geraet_sichtbar_v196*"` = leer) | FALSCH |
| 10 | S2-Gegenbeweis im Fight: `move=(0.79,0.62) tasten=1 n=3720` (Z.1042) und `move=(-0.55,-0.84) tasten=1 n=5160` (Z.1451) | NUTZER_FEHLER U2 Z.70-72, COUCH_GATE Z.20-22, HANDOVER_S1 Z.37-38 | `host_v195b.log:1042` und `host_v195b.log:1451` wortgleich | BELEGT |
| 11 | Ursache U1 vor dem Fix: DEATH Z.1043/1511/2086, OVER Z.1046/1514/2089, 6 NEUSTART-Zeilen 1058/1059/1360/1627/1628/1929, `runde=1` | BUGLISTE B196-1, HANDOVER_S1 Z.10-14 | Alle acht Zeilennummern treffen zu (z.B. `host_v195b.log:1046 [KERN][OVER] alle_liegen=true modus=kern overlay=handy`); `[KERN][OVER]`=3, `[KERN][NEUSTART]`=6 (=2 Neustarts, deckt „3 Tode / 2 Neustarts") | BELEGT |
| 12 | Nachher-Lauf `solo196_srv.log`: 0 OVER, 0 NEUSTART, 0 SCRIPT ERROR, 1 Revive | BUGLISTE B196-1, HANDOVER_S1 Z.20-23 | `solo196_srv.log`: OVER=0, NEUSTART=0, SCRIPT ERROR=0; `:851 [KERN][SOLO][REVIVE] slot=2 grund=kein_partner over_verhindert=true hp=3 runde=0` | BELEGT |
| 13 | A/B-Diag: ohne Fix `PASS=false`, mit Fix `PASS=true` | HANDOVER_S1 Z.15-19, BUGLISTE B196-2 | `solo196_diag_OHNE_FIX.log:311 [SOLO196] PASS=false kein_over=false revive_hp=0` / `solo196_diag.log:311 [SOLO196] PASS=true kein_over=true revive_hp=4` | BELEGT |
| 14 | B196-2 behoben: genau 1x Solo-Revive pro Runde, `verbleibend=0` | COUCH_GATE Z.38-42, HANDOVER_ALLE Z.11 | `gesamt_srv.log:843 [KERN][SOLO][REVIVE] ... verbleibend=0` (genau 1 Treffer) — Beleg existiert, die Diagnose selbst ist seit 28.11. zurueckgenommen | BELEGT |
| 15 | B196-3 nachher: `drift7=176.83 -> 0.00 px / 60 ticks -> OK` | BUGLISTE B196-3, COUCH_GATE Z.29, HANDOVER_A4 Z.25-26 | Nur die Vorher-Seite belegt: `verify_AB_head.log:8 [PROBE][B196-3] drift7=176.83 px / 60 ticks grenze=30.00 -> DRIFT=OFFEN`. Kein Log im Repo enthaelt `drift7=0.00` oder `-> OK` | UNBELEGT |
| 16 | 2-Prozess-Lauf `fix196`: 10x `input slot=2 move=(≠0) tasten=1` | HANDOVER_A4 Z.35-37, COUCH_GATE Z.33-35 | `fix196_srv.log:819 [MP][SERVER] input slot=2 move=(0.89,0.45) tasten=1 n=120`; 10 Input-Zeilen, 10x `tasten=1` | BELEGT |
| 17 | Client `korrekturen=2 drift=13` („vorher 1192/2446") | HANDOVER_A4 Z.40-41, BUGLISTE B196-3 | Nachher belegt: `fix196_cli.log:386 ... korrekturen=2 drift=13 verlust=0`. Kein Log enthaelt `korrekturen=1192` — Vorher-Werte ohne Artefakt | UNBELEGT |
| 18 | B196-4: „8x `[MP][SCHUSS] ... d=12.0`, Kriterium d<=40 erfuellt" ⇒ kein Code-Fehler | COUCH_GATE Z.43-47, NUTZER_FEHLER Z.50-53 | `b196_4_srv.log` enthaelt **16** solcher Zeilen (Z.818–941), alle `d=12.0`; Zahl falsch, und die Messung verglich `weapon_holder` mit `fig` (derselbe Node) — als Beweis untauglich, B196-4 am 28.11. wieder offen | FALSCH |
| 19 | B196-5: A/B `verify_exit=1 PROBE_FAIL=2` vs. `0/0 [VERIFY] OK` | BUGLISTE B196-5, HANDOVER_A4 Z.19-21 | Vorher belegt: `verify_AB_head.log:8` `PROBE_FAIL=2` + `[VERIFY] FEHLER`, dazu `[VERIFY] PROBE_MONSTER: keine Ausgabe`. Nachher: kein Log im Repo enthaelt `[VERIFY] OK` oder `PROBE_FAIL=0` | UNBELEGT |
| 20 | S2 am Geraet: `move=(-0.50,0.77)` Z.1669 plus `tasten=1` Z.1704/2284 | COUCH_GATE Z.22-23, HANDOVER_GERAET Z.20-21 | `geraet_host_v196.log:1669` = `move=(-0.50,0.77) tasten=**0**`; `:1704`/`:2284` = `move=(0.00,0.00) tasten=1`. Die Verknuepfung „Stick + Feuer gleichzeitig" steht in keiner der zitierten Zeilen | FALSCH |
| 21 | „`move≠0 tasten=1` im selben Sample ist am Geraet nicht erzeugbar / `tasten=1` fehlt" | COUCH_GATE Z.22-24, HANDOVER_GERAET Z.40-42 | `geraet_host_v196.log` hat 8x `tasten=1`, davon 4 mit move≠0: `:3070 [MP][SERVER] input slot=2 move=(1.00,-0.09) tasten=1 n=22680` | FALSCH |
| 22 | Host bindet WLAN-IP (nicht VPN): `gewaehlt=100.83.194.244` → `bind=100.83.194.244` | COUCH_GATE Z.55-57 | Zitat existiert: `host_v194b.log:294 [TRANSPORT][SRV] bind=100.83.194.244 port=7777 err=0`. Aber 100.64/10 ist CGNAT/VPN-Bereich; spaetere Laeufe binden `192.168.0.27` (`echter_client.log:417`, `geraet_final_srv.log:294`) | BELEGT |
| 23 | B196-7: Fix im Repo, Vorpruefung gruen (`verify.sh`, downed-Diag `GESAMT PASS=true`), aber Abnahme fehlt | BUGLISTE B196-7 | `b196_2_diag.log:317 [SOLO196] GESAMT PASS=true (B14=true B15=true)`; `[VERIFY] OK` nirgends als Log vorhanden | UNBELEGT |
| 24 | backlog S1: „Alle lokal belegbaren Bugs behoben … B196-4 war eine Fehldiagnose" | backlog.md Z.16-20 | Widerspricht SPEC_B196_7 Z.74-81 (B196-2 Fehlfix zurueckgenommen, B196-4 wieder offen) und `geraet_final_srv.log` (2x OVER, 24 NEUSTART-Zeilen) | FALSCH |
| 25 | Dateizuordnung: `echter_client.log` = Bildschirm/Host, `echter_host.log` = Spieler/Client | Auftragskontext | `echter_client.log` enthaelt `[MP][SERVER]`, `[TRANSPORT][SRV] bind=192.168.0.27` (Z.417), 194x `[COUCH][KAM]`; `echter_host.log` enthaelt 2004x `[CLIENT][INPUT]` und keine Server-Zeile | BELEGT |

## 2) Widerrufene Diagnosen

| Diagnose | widerrufen am | Grund (mit Beleg) |
|---|---|---|
| B196-2 „1 Revive dann OVER" = behoben | 28.11.2026 | Fehlfix: hat den OVER→NEUSTART-Loop reaktiviert. `geraet_final_srv.log:1405/1406` (`[KERN][NEUSTART] grund=handy ... runde=1`), `[KERN][OVER]`=2; `final_handy_c.png` zeigt die klebende Karte. Der zugehoerige B15-Beleg (`b196_2_diag.log:317 PASS=true`) wurde am falschen Kriterium gemessen und gilt nicht mehr |
| B196-4 „kein Code-Fehler, Schuss sitzt (d=12.0)" | 28.11.2026 | Tautologisch: `[MP][SCHUSS]` verglich `weapon_holder.global_position` mit `fig.global_position`, beides derselbe Node ⇒ Abstand ist immer der `_hand_offset`. Ueber den Schuss-Ursprung im Bild sagt das nichts. B196-4 wieder offen |
| „23x Solo-Revive / 46 Death-Zeilen" (Revive-Kaskade-Ausmass) | 28.11.2026 | Neuzählung `geraet_host_v196.log`: 118 Revives, 118 Tode. Die Kaskade existiert, das Ausmass war um Faktor ~5 zu klein |
| „input=0 durchgehend" als Ursache der OVER-Karte | 28.11.2026 | `geraet_final_srv.log`: 38 Zeilen mit move≠0, 8x `tasten=1`, 16x `[MP][FEUER]` — der Joystick war nicht durchgehend tot; die Kausalkette „Touch tot → steht → stirbt" ist so nicht belegt |
| Screenshot `geraet_sichtbar_v196.png` als Geraete-Abnahme | 28.11.2026 | Datei existiert nicht im Repo |
| „B196-2 Revive-Kaskade behoben (genau 1 Revive)" | 28.11.2026 | Mit B196-2 zurueckgenommen; Zaehler, Reset und B15-Test wurden entfernt |

## 3) Behauptungen ohne Beleg — duerfen nicht als erledigt gefuehrt werden

- **A1 komplett** (B196-7): alle drei Code-Aenderungen (`gm_downed.gd`, `gm_mp_events.gd:_handy_hud_aktualisieren`, `handy_hud.gd:setze_phase`) — SPEC_B196_7 nennt sie selbst „UNBELEGT".
- **`drift7=0.00` / „DRIFT=OK"** nach dem B196-3-Fix: kein Log mit diesem Wert; nur die Vorher-Zahl 176.83 ist belegt.
- **`[VERIFY] OK (alle Proben PASS)` / `PROBE_FAIL=0`** nach dem B196-5-Fix: kein Log-File; der einzige A/B-Lauf zeigt `PROBE_FAIL=2` und `PROBE_MONSTER: keine Ausgabe`.
- **„vorher `korrekturen=1192 drift=2446`"**: kein Log enthaelt diese Werte.
- **Handy-Screenshot „Welt ohne OVER-Karte"**: existiert nicht; der einzige Beleg-Screenshot zeigt die Karte.
- **`snaps/s=20` am Handy im OVER-Zustand**: nur im Doku-Text, kein logcat-Artefakt.
- **B196-3 am echten Handy behoben (A5)**: nie belegt, in den Docs selbst als offen gefuehrt.
- **Zwei Host-Fenster-Screenshots im Abstand von 5 s** (`lokal_welt_t0.png` 808021 B, `lokal_welt_t1.png` 797405 B): Dateien existieren, aber kein Log verweist darauf; Datei-mtime-Abstand ist 60 s (18:00 → 18:01), nicht 5 s. Zuordnung zu einem bestimmten Lauf ist nicht belegbar.
- **`lokal_hud_t0.png`** (408605 B): gleiche Lage — Datei da, kein Log-Bezug, Aussage „keine OVER-Karte" nicht geprueft.
- **U3 „Client sendet Feuer-Bit"**: `echter_host.log` 2004/2004 `feuer=false`; `echter_client.log` 0x `[MP][FEUER]`, 0x `[MP][SCHUSS]`.
- **Bind „WLAN-IP 100.83.194.244"**: Zitat belegt, Einordnung als WLAN nicht (100.64/10 = CGNAT/VPN).
- **`23x REVIVE`** als Geraete-Messung: Zahl falsch (118), damit auch jede darauf gestuetzte Aussage.

### Abweichungen zu den uebergebenen Messwerten

In den genannten Logs nicht reproduzierbar; neu gezaehlt:

| uebergeben | gemessen |
|---|---|
| SOLO_REVIVE=9 (`echter_client.log`) | **53** (`:1014` … `:2844`), bei 53 Toden in t=1…407 s |
| INPUT_GESAMT=54 / MOVE_NEQ0=16 | **199** Input-Zeilen / **22** mit move≠0 (alle `tasten=0`) |
| Kamera (640,700)→(777,185) | (777,185) ist Zwischenstand `:1121`; letzte Zeile `:2869` = **(2298,360)** |
| TASTEN1=0 „in beiden Logs" | gilt fuer den echter-Lauf (0/199); `lokal_srv.log` = **22/22** `tasten=1`, `geraet_host_v196.log` = **8** |
| `final_handy_c.png` = OVER-Karte | bestaetigt (Sichtpruefung), aber HUD zeigt `FPS 59`, nicht `snaps/s` |

## 4) Abnahmekriterien A1 (SPEC_B196_7 Z.44-57) — Status

| Kriterium | Status | Begruendung |
|---|---|---|
| 1. Handy-Screenshot im laufenden Run (`hp>0`), keine OVER-Karte, Joystick + Feuer sichtbar | **NICHT erfuellt** | Kein solcher Screenshot vorhanden. `final_handy_c.png` zeigt das Gegenteil: Karte ueber dem HUD (`hp=5/5`, `RUNDE 0`), Joystick/Feuer verdeckt |
| 2. Host-Log ueber 120 s und nach ≥2 Toden: `OVER=0`, `NEUSTART=0`, `WAVE][RESET=0`, `SOLO][REVIVE>=2` | **erfuellt** | `echter_client.log` (t bis 407 s): OVER=0, NEUSTART=0, `[WAVE][RESET]`=0, REVIVE=53. Einschraenkung: 53 Tode im selben Lauf — das Kriterium ist formal erfuellt, „spielbar" belegt es nicht |
| 3. Touch-Beleg: ≥3 Zeilen `input slot=2 move=(≠0) tasten=1` bei gleichzeitig gehaltenem Joystick + Feuer | **NICHT erfuellt** | Abnahmelauf `echter_client.log`: 0x `tasten=1` bei 199 Input-Zeilen. Es gibt 22 solche Zeilen in `lokal_srv.log:706-971` (2-Prozess) und 4 am Geraet (`geraet_host_v196.log:3070`), aber in anderen Laeufen und ohne Beleg fuer gleichzeitiges Halten |
| 4. Zwei Host-Fenster-Screenshots im Abstand 5 s, Figur >50 px bewegt, keine OVER-Karte | **NICHT erfuellt** | `lokal_welt_t0/t1.png` existieren (808021/797405 B), sind aber keinem Lauf zugeordnet, liegen 60 s auseinander und wurden hier nicht geoeffnet. Bewegung ist nur per Log belegt (`echter_client.log:882` (640,700) → `:2869` (2298,360)) |
| 5. `SCRIPT ERROR=0` beidseitig | **erfuellt** | `echter_client.log`=0, `echter_host.log`=0 (kein Treffer fuer „ERROR"), zusaetzlich `lokal_srv.log`=0 / `lokal_cli.log`=0 |

**Ergebnis: 2 von 5 Kriterien erfuellt (2 und 5), 3 nicht (1, 3, 4).** A1 bleibt `[ ]`. Die bisherige Formulierung „4 von 5, nur `tasten=1` fehlt" ist zu optimistisch: Kriterium 1 ist durch den einzigen vorhandenen Geraete-Screenshot widerlegt, Kriterium 4 hat kein verwertbares Bildpaar.
