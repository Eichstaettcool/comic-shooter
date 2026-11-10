# STATUS — v1.61 (10.11.2026, 00:30) — Verifikation

Spec: `project/SPEC_VERIFIKATION_V161.md` (Status-Tabelle dort, pro Punkt mit Beleg).
Gate: `bash tools/pruef_gate.sh` · Bericht: `pruefbericht/GATE_*.md` · Logs: `logs_gate/`

## Was gefixt wurde (mit Beleg)

| Block | Ursache (gemessen) | Fix | Beleg |
|---|---|---|---|
| D1–D6 Hüte | Augenband war ein Pixel-Heuristik-Ergebnis: bei GRINSER (weisse Joker-Maske) war **jede** Gesichtszeile „Auge" (Band 12..24), bei blauer Iris wurde nichts gefunden → Hut wurde ins Gesicht geschoben. Zusätzlich hob die Regel „Hutoberkante nicht über der Silhouette" den Hut wieder auf die Augen. | Augenmitte wird beim **Zeichnen** registriert (`GenCharacters.EYE_REG`, `GenConcepts.LAST_EYES`); Platzierung: Unterkante = Kopf + `HAT_SEAT`, hart begrenzt auf 2 px über der Augenoberkante; alte Lift-Regel entfernt. ROBOTER und MARS-MARSCHALL hatten **gar keine Augen** → nachgezeichnet. | `[HATGATE][ERGEBNIS] kombis=408 fehler=0` (vorher 300), `[HATMX][ERGEBNIS] kombis=425 kaputt=0`, je Rig `augen_sichtbar=18/18` |
| A2/A4 Runden Volt | `VOLT_TROOPER` ist `ranged` und schoss mit **hart verdrahteten 2 Schaden** (`spawn_projectile(...,2,240)`), obwohl der Runden-Modus ihn auf 1 herunterrechnet | Geschossschaden kommt aus `damage_amount` (6 Aufrufstellen) | `[WAVE][ENDE] runde=1 getoetet=8/8 dauer=4.3`, Bot erreicht `welle=2` (vorher tot nach 20 s) |
| A3 Bedrohung | — | Messung statt Umstellung | Rundenlänge R1: earth 4.7 s · mars 4.5 · jungle 3.4 · volt 6.0 (alle ≤ 40 %) |
| A5 Geister-Runde | Ein einzelner RED blieb 120 s stehen (`12× feld={"RED":1}`), Runde endete nie | Steck-Fest-Erkennung: 6 s ohne Bewegung > 14 px und > 700 px entfernt → in Spielernähe neu setzen (`[WAVE][GEIST]`) | Runde 6: 72.7 s → **5.2 s**; 0 WATCHDOG-Zeilen |
| C1/C2 LAN | Diag rief `NetManager.begin_run()` — ein **lokaler** Aufruf ohne RPC; der Client bekam nie ein Startsignal (deshalb `monster_schnitt=0.00`, Karte blieb die eigene). Zusätzlich fehlte `_send_coop_init()` im Testpfad. | Diag fährt jetzt den echten Pfad `h_start_run()` → `coop_begin.rpc()` + `_send_coop_init()` | `[LAN][RUNSTART] rolle=client …`, `[LANGATE][ERGEBNIS] client monster_schnitt=1.78` |
| C3 Geschosse | Gegner-Geschosse wurden nie gespiegelt (nur Spieler-Schüsse) | `[LAN][PROJ]`-RPC (`h_send_enemy_shot` → `enemy_shot_synced`) + Sicht-Geist beim Client | `[LAN][PROJ] host_sendet=true … dmg=1 spd=175` · `[LAN][PROJ] client=true pos=(2099,1326)` |
| C4 Ruckeln | Client blockierte 3,2 s beim Run-Texturaufbau **mitten in der Verbindung** → ENet warf ihn raus („Verbindung zum Host verloren"). Ursache gemessen: `[MAP][ZEIT] fluss_ms=3258` = `_ensure_run()` | Run-Texturen werden jetzt **vor** dem Beitritt gebaut (`start_lan_join` → `TextureManager.prebuild_run()`) | `[LAN][PREBUILD] run_texturen ms=3030`; danach Client `p50=6.9ms p95=7.6ms` |
| B4 Mindestbesatz | Nachschub kam alle 1,2 s EIN Gegner bei 620–780 px → lief dem Spieler hinterher, Feld fiel auf 0 | bis zu 2 Gegner je Takt bei 380–520 px | `aktiv=0`-Zeilen: **0** (vorher mehrfach über 15 s), Bot lebt 156 s |
| E1 Profil-Isolation | Gate sicherte nur am Ende | Hash vor/nach + Rückstellung nach **jedem** Gate | `[E1] BESTANDEN Profil-Isolation: sha256 vor=nach=55458b5a…` |
| E2 Golden deterministisch | `mini` las `active_map` aus dem Profil | Karte im Szenario fest (`gm.active_map = "mars"`) | `[MINI][KARTE] karte=mars fest=true`; Golden 8/8 |
| E4/E6 | Bericht/Exit nicht geprüft, Frames nicht im Gate | `[GATE][E4] … passend=true`; G7 prüft `p95 ≤ 20 ms` je Seite | s. Gate-Bericht |

## Messwerkzeug-Fehler, die dabei gefunden wurden

1. **`partner_jetzt` statt `partner_gesehen`** im Gate: der Client beendet sich ~5 s vor dem Host, deshalb war der Host-Wert am Ende immer `false` — der LAN-Test war nie grün zu bekommen.
2. **`--headless` im Golden-Check**: headless liefert einen **quadratischen** Canvas (1920×1920). Die Klick-Tests (`[SHOP][BACK]`) treffen dann keine Knöpfe → `shop` meldete 12 Diffs, obwohl das Spiel in Ordnung war. Jetzt: echtes Fenster **außerhalb** des Bildschirms (`--resolution 1920x1080 --position -3000,-3000`).
3. **Ungleiche Messfenster** im LAN-Test (Host 26 s, Client 12 s) → Gegnerzahl nicht vergleichbar. Neu: `monster_schnitt12` (letzte 12 s des Hosts).
4. **`ENetPacketPeer.set_timeout`-Argumente** falsch herum (`limit` ist ein Paketzähler, nicht ms) — Godot meldete „Timeout limit must be less than minimum timeout".
5. **`begin_run()` als lokaler Aufruf** statt `h_start_run()` (s. o.) — der Diag-Test hat monatelang „Client sieht keine Gegner" gemessen, ohne je einen Lauf zu starten.

## Letzter Gate-Lauf (10.11. 00:56, `pruefbericht/GATE_20261110_005601.md`)

| Gate | Ergebnis |
|---|---|
| G1 Modell | BESTANDEN (`version=1.61 fehler=0`) |
| G2 Golden | BESTANDEN (8/8) |
| G3 Hutmatrix | BESTANDEN (425/0) |
| G4 Hutgate | BESTANDEN (408/0) |
| G5 Runden | **DURCHGEFALLEN** — Erde und Volt im Lauf gestorben (Runde 1), Mars/Jungle ok |
| G6a/b Endlos | BESTANDEN |
| G7 LAN | BESTANDEN (host 3.33 / client 1.53, Projektile 1, p95 19.7/19.2 ms) |
| G8 Build | BESTANDEN (1.61, signiert) |
| E1 Profil | BESTANDEN (Hash vor=nach) |
| E4 Bericht | BESTANDEN |

**9 von 10 Gates grün.** Offen: G5 — der Bot-Proxy ist bimodal (gleiche Karte, gleiche Stufe: Welle 1 bis 4 in vier Läufen).

## Offen / bewusst nicht erledigt

- **A5 Runden 9–10**: Runde 1–8 laufen durch (god-Modus-Messung, 0 Hänger), Runde 9 war nach 140 s noch offen (27 Gegner, `max_aktiv`-Deckel). Kein Hänger, aber Runde 9/10 nicht abgeschlossen gemessen.
- **A6 Boss-Kadenz**: Code setzt Mini-Bosse ab **Runde 8** (gerade Runden 8–14), nicht 5/10 wie die Spec annahm. Nachgewiesen: `[WAVE][BOSS] runde=8 … hp=76 anteil=45.0%` + `[WAVE][ENDE] runde=8 getoetet=20/20` (Runde endet nach Boss-Tod, god-Modus).
- **C4 Dauerlösung**: Die 3,0 s Blockade beim Run-Texturaufbau ist nur verlegt (vor den Beitritt), nicht in Häppchen zerlegt. Nächster Schritt: `gen_run` wie `boot_steps()` in Schritte teilen.
- **C5** ist über gleiche 12-s-Fenster geprüft (Delta ≤ 2); ein echter Desync-Test (gleiche Gegner-IDs je Sekunde) fehlt.
- **F5**: Kein Gerät in `adb devices` → APK-Installation **nicht am Gerät getestet**.

## Builds

- `dist/ComicShooter-v161.apk` — **31 797 469 B**, `versionCode=61 versionName=1.61`, `apksigner verify` rc=0, Zertifikat **CN=Godot** (SHA-256 `4ee47a2b…` = identisch mit v1.60)
- `dist/ComicShooter-v161.exe` — 112 393 544 B, Smoke: `[BUILD] Versionsanzeige v1.61 aktiv (Build 61)`, `[BAL][ENDE] fehler=0`
- Kopien: `C:/Users/vince/Downloads/ComicShooter-v161.apk` / `.exe`
- SHA-256 (Anfang): APK `45079276b60e4255…`, EXE `1bf29021492f1e6f…`

### Warum die erste v1.61-APK nicht installierbar war (Beleg)

`--export-release` baut ohne `keystore/*` im Preset **keine** Signatur („Release-Keystore
konnte nicht gefunden werden"), die Datei war 29 937 873 B und unsigniert; nachsigniert mit
dem **Android**-Debug-Key (`CN=Android Debug`, `3a2b444b…`) → andere Signatur als das
installierte v1.60 (`CN=Godot`, `4ee47a2b…`) → Android verweigert das Update.

Richtig ist `--export-debug`: Godot signiert dann mit
`C:/Users/vince/AppData/Roaming/Godot/keystores/debug.keystore` (`CN=Godot`), 31 797 469 B.
Beleg am Emulator (v1.60 vorinstalliert): `adb install -r` → **Success**,
`dumpsys package` → `versionCode=61 versionName=1.61`, Prozess läuft (`pid`), Godot-Splash
gerendert (`Vulkan … llvmpipe`), 0 `FATAL EXCEPTION`.
