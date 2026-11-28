# KONZEPT B — Couch-Lobby-UI (Hunyuan)

**Projekt:** Comic Shooter · 2D-Topdown-Couch-Multiplayer · Godot 4
**Rolle:** Senior Produkt-/UX-Designer
**Geltungsbereich:** AUSSCHLIESSLICH Couch-Modus. Ein Bildschirm (PC/TV) zeigt die Welt, 1–4 Handys sind Controller im selben WLAN (ENet, Port 7777, Snapshots ~20/s, Slots 2..4). Kein Solo, kein Internet-Multiplayer.
**Stand:** gegen Ist-Zustand v1.92 (im Code verifiziert laut Brief).
**Ziel:** Eine vollständige, umsetzbare Design-Spezifikation — mit echten Zahlen, damit daraus PNG-Mockups gerendert werden können.

> **Begründete Annahmen (gekennzeichnet, wo nicht vom Nutzer festgelegt):**
> - **AA1:** Referenz-Auflösung Bildschirm = **1920 × 1080 px (16:9)**, Skalierung über Godot `Canvas` / `stretch_mode = canvas_items`, `aspect = expand`. Alle px-Werte beziehen sich darauf; Prozentwerte ergänzen für responsive Anker.
> - **AA2:** Referenz-Auflösung Handy = **1080 × 1920 px (9:16, Porträt)**, Safe-Area 44 px oben / 34 px unten. Touch-Zonen nach Daumen-Erreichbarkeit.
> - **AA3:** Es gibt genau **4 Slots**; Slot 1 = BILDSCHIRM (Host, immer belegt), Slots 2–4 = Handys. Spielmodus-Optionen: **ENDLOS / RUNDEN / CHALLENGE**. Schwierigkeit: **LEICHT / NORMAL / HART**. Karten (aus Modus-Ableitung, AA4): **"HINTERHOF" / "LAGERHALLE" / "DACHGARTEN"** — austauschbar, Namen dienen dem Wireframe.
> - **AA4:** Brief nennt "Karte + Schwierigkeit + Modus sichtbar" (A3), legt aber nur Modus + Schwierigkeit als *einstellbar* fest. Annahme: **Karte wird vom Bildschirm gewählt** (Host-Rollenrest, kein Veto bzgl. Modus/Schwierigkeit) und ist auf allen Geräten *sichtbar*; Konfliktregel "letzte Änderung gewinnt" gilt für Modus/Schwierigkeit von jedem Gerät. Kartenwahl ist bewusst NICHT auf Handys, um A4 wortgetreu zu erfüllen und die reduzierte Lobby klein zu halten.
> - **AA5:** "bereit/frei" (A2) = Bereitschafts-Flag pro Spieler. Start-Bestätigung (A1) = Bildschirm drückt START; **zusätzlich** müssen alle *belegten* Slots BEREIT sein, sonst START gesperrt mit Wartetext. Annahme: Handys können BEREIT toggeln, Bildschirm-Slot ist automatisch bereit.
> - **AA6:** Konflikt "letzte Änderung gewinnt" wird über einen monotonen `rev`-Zähler + Server-Zeitstempel gelöst (siehe Abschnitt 4), nicht über Client-Uhr.

---

## 1. Ist-Zustand → Soll (kurz: was fehlt konkret)

| # | Ist (v1.92) | Soll (dieses Konzept) | Anforderung |
|---|-------------|------------------------|-------------|
| 1 | Rollen-Screen "WER SPIELT?" (SPIELER / BILDSCHIRM) bei **jedem** Start | Rollenwahl bleibt **einmaliger** Einstieg; danach führt die Startkachel in die **Lobby vor JEDER Runde** | A1, A5 |
| 2 | Lobby rudimentär (`show_lobby`, Spielerliste im Kern), **ohne** Karten-/Schwierigkeits-Wahl je Gerät, **ohne** "schickes" Fenster | Eigenständiges, gerendertes **Lobby-Fenster** mit Spielerkarten, Karten-Vorschau, Modus-/Schwierigkeits-Toggles, START, Statuszeile | A1, A2, A3 |
| 3 | Handy zeigt **nur HUD + Touch** (Joystick + Feuerknopf), keine Welt | Handy zeigt **zusätzlich eine eigene, reduzierte Lobby** MIT Bedienung (Modus, Schwierigkeit, BEREIT, eigener Slot) | A4, Nutzer-Entscheid |
| 4 | Einstellungen (Modus/Schwierigkeit) nicht je Gerät änderbar | **JEDES** Gerät (Bildschirm + Slots 2–4) darf Modus UND Schwierigkeit umstellen | A4 |
| 5 | Kein Live-Sync für Einstellungen, kein Konfliktmodell | Jede Änderung sofort für **alle** sichtbar; **kein** Host-Veto, **letzte Änderung gewinnt** | Nutzer-Entscheid |
| 6 | Kein Modus-Wechsel-Konzept währender Runde / kein Verlassen des Couch-Modus | Definierte Wechsel (Rolle, Spielmodus), Sperre + Hinweis bei laufender Runde, sauberer Exit | A5 |
| 7 | Startkachel heißt **"LAN SPIEL"** | Neuer Text + Icon + Begründung (Abschnitt 6) | A6 |
| 8 | Kein Onboarding, kein Bereit-Feedback, keine Leer-/Fehlerzustände, kein Countdown | 7 kreative UX-Ideen mit Begründung (Abschnitt 7) | A7 |
| 9 | Keine renderbare Maß-/Farb-/Typo-Spezifikation | **Layout-Spezifikation mit echten Zahlen** (Abschnitt 8) inkl. EN-Text-zu-Bild-Prompts | Brief + Zentrale |

**Kurzfassung:** Es fehlt nicht das Netz (das steht), sondern die **gemeinsame, bidirektionale Lobby-Oberfläche** — auf dem großen Schirm als Überblick, auf jedem Handy als bedienbare Miniatur — plus die Regeln, wer wann was ändern darf und wie der Start verbindlich wird.

---

## 2. Lobby-Fenster am BILDSCHIRM

**Rahmen:** 1920 × 1080 px, Hintergrund = abgedunkelte Welt (`#0D0F14` @ 82 % Alpha), darauf ein zentriertes Panel **1600 × 900 px** bei **x=160, y=90**. Comic-Rahmen: 6 px schwarze Outline (`#12131A`), 3 px gelber Innenstrich (`#FFD23F`), Eckenradius 18 px, harter Schlagschatten 10 px / +14 px Versatz (`#000000` @ 55 %). Kein weicher Gradient — flacher Comic-Look.

### ASCII-Wireframe (Maßstab ~1 Zeichen ≈ 20 px, vereinfacht)

```
┌──────────────────────────────────────────────────────────────────────────────────┐ x=160,y=90 · 1600×900
│ ▌ COUCH-LOBBY                                        [ RUNDE 1 / 4 BELEGT ]  ✕ │  Kopfleiste h=88
│ ─────────────────────────────────────────────────────────────────────────────── │
│  SPIELER                                                                       │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐            │
│  │ █ S1 ●       │ │ █ S2 ●       │ │ ░ S3 ○       │ │ ░ S4 ○       │            │  4 Karten 352×210
│  │  BILDSCHIRM  │ │  MIA         │ │  FREI        │ │  FREI        │            │  Gap 24, x=220…
│  │  GELB  #FFD23F│ │  PINK #FF5D8F│ │  wartet…     │ │  wartet…     │            │
│  │  ● BEREIT    │ │  ● BEREIT    │ │  ○ —         │ │  ○ —         │            │
│  └──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘            │
│                                                                                  │
│  KARTE                          EINSTELLUNGEN (jeder darf umstellen ↓)          │
│  ┌────────────────────────┐     ┌──────────────────────────────────────────────┐  │
│  │  [ VORSCHAU ]          │     │ MODUS      [ ENDLOS ][ RUNDEN ][CHALLENGE]  │  │
│  │   HINTERHOF ▸           │     │            ^gewählt = gelb gefüllt         │  │
│  │   Topdown-Miniaturbild  │     │ SCHWIERIGKEIT [ LEICHT ][ NORMAL ][ HART ]  │  │
│  │   560 × 200 px          │     │            ^gewählt = gelb gefüllt         │  │
│  │   ‹ HINTERHOF ›         │     │  ⓘ "Mia hat MODUS auf RUNDEN gestellt"      │  │
│  └────────────────────────┘     └──────────────────────────────────────────────┘  │
│                                                                                  │
│  STATUS: ● 2 von 2 belegten Slots bereit · Änderungen live für alle               │
│                                        ┌───────────────────────────────────┐     │
│                                        │      ▶  START  (3…2…1)           │     │  320×88, grün
│                                        └───────────────────────────────────┘     │
└──────────────────────────────────────────────────────────────────────────────────┘
```

### Elemente (exakt)

| Element | Inhalt | Zustände |
|---------|--------|----------|
| **Kopfleiste** | Titel "COUCH-LOBBY" (Comic-Bold 44 px), rechts Zähler "RUNDE 1 / 4 BELEGT" (24 px) + Schließen `✕` (führt zurück zur Kachel, nicht zum Spiel) | Standard / Hover(`✕`) |
| **Spielerkarte S1–S4** | **Slot** ("S1"…"S4", 20 px Badge oben links), **Name** (32 px; S1 = "BILDSCHIRM", S2–4 = Gerätename, leer = "FREI"), **Farbe** (Farbbalken 8 px + Hex-Text 18 px), **Bereit-Punkt** (⌀ 22 px: `●` grün `#3DDC84` = bereit, `○` grau `#5A6070` = frei/nicht bereit), Label "BEREIT"/"WARTET…" (20 px) | Belegt-Bereit / Belegt-Wartet / Frei(Leer, gestrichelter Rand) / Hover |
| **Farbzuweisung (AA)** | S1 `#FFD23F` Gelb · S2 `#FF5D8F` Pink · S3 `#4CC9F0` Cyan · S4 `#9B5DE5` Violett — fest pro Slot, wird auch im Spiel-HUD genutzt | — |
| **Karten-Vorschau** | Miniatur-Topdown-Bild 560 × 200 px, darüber Kartenname "HINTERHOF" (28 px), darunter Pager `‹ HINTERHOF ›` (nur Bildschirm wählt, AA4) | Standard / Hover(Pfeile) / Gewählt(Rand gelb) |
| **MODUS-Toggles** | 3 Segmente: `ENDLOS` / `RUNDEN` / `CHALLENGE`, je 200 × 64 px, EINER aktiv | Standard / Hover / **Gewählt** (Füll `#FFD23F`, Text `#12131A`) / Gesperrt (Runde läuft) |
| **SCHWIERIGKEIT-Toggles** | 3 Segmente: `LEICHT` / `NORMAL` / `HART`, je 200 × 64 px, EINER aktiv | wie oben |
| **Live-Hinweiszeile** | `ⓘ "<Name> hat MODUS auf RUNDEN gestellt"` — 4 s einblenden, wer zuletzt geändert hat (Abschnitt 4) | Ein / Aus |
| **Statuszeile** | `● 2 von 2 belegten Slots bereit · Änderungen live für alle` (22 px). Bei fehlender Bereitschaft: `⏳ Warte auf BEREIT von: S3, S4` | Ok(grün) / Warten(amber `#FFB703`) / Fehler(rot) |
| **START-Button** | 320 × 88 px, `▶ START`, grün `#3DDC84`, schwarze Outline 5 px, Text 40 px. **Nur Bildschirm** löst Start-Bestätigung aus (A1). Bei Klick: 3-2-1-Countdown (Abschnitt 7) | Aktiv / Hover / **Gesperrt** (grau `#3A3F4B`, Text "START — alle müssen bereit sein") / Countdown |

**Wartetexte (konkrete Strings):**
- Kein Handy verbunden: `Noch keine Handys verbunden — WLAN + Port 7777 · Code: COUCH-4B7` (Onboarding, Abschnitt 7).
- Belegt aber nicht bereit: `⏳ Warte auf BEREIT von: S2` (dynamische Slotliste).
- Alle bereit: `● Alle bereit — START drücken!`
- Runde läuft: `🔒 Einstellungen gesperrt, solange die Runde läuft.`

---

## 3. HANDY-Lobby (reduziert)

**Rahmen:** 1080 × 1920 px Porträt, Vollfläche `#0D0F14`. Safe-Area: oben 44 px (Statusleiste), unten 34 px. Alles Bedienbare liegt in der **unteren Daumen-Zone** (y = 1150…1860), alles Informative im **oberen Blickfeld** (y = 44…1050). Kein Scrollen, kein Menü-Baum, keine Welt, keine Karte — ein Screen, ein Daumen.

### ASCII-Wireframe (Porträt, vereinfacht)

```
╔══════════════════════════════════════╗ 1080×1920
║ ● S2  MIA              ▮▮▮ WLAN  ✕ ║  Kopf h=110, y=44
║  PINK #FF5D8F                        ║
╠══════════════════════════════════════╣
║        C O U C H - L O B B Y         ║  36 px, y=190
║   ┌──────────────────────────────┐   ║
║   │  KARTE: HINTERHOF             │   ║  nur Info, 56 px, y=260
║   │  MODUS: RUNDEN                │   ║  (AA4: Karte nicht wählbar)
║   │  SCHWIERIGKEIT: NORMAL        │   ║
║   └──────────────────────────────┘   ║
║                                      ║
║   ⓘ "Du hast MODUS auf RUNDEN …"     ║  Live-Hinweis, 4 s
║                                      ║
║   ┌──────────────────────────────┐   ║
║   │  3 / 4  SPIELER · 2 BEREIT   │   ║  Mini-Status, y=980
║   └──────────────────────────────┘   ║
║                                      ║
║  ── DAUMEN-ZONE (ab y=1150) ───────  ║
║  MODUS          ← 1 Tap = weiter →   ║
║  ┌────────┬────────┬────────┐        ║
║  │ENDLOS  │ RUNDEN │CHALLEN.│        ║  3 × 320×150, y=1200
║  │        │ █GEWÄHLT│       │        ║
║  └────────┴────────┴────────┘        ║
║  SCHWIERIGKEIT                       ║
║  ┌────────┬────────┬────────┐        ║
║  │LEICHT  │ NORMAL │ HART  │        ║  3 × 320×150, y=1400
║  │        │ █GEWÄHLT│       │        ║
║  └────────┴────────┴────────┘        ║
║                                      ║
║  ┌──────────────────────────────┐    ║
║  │      ●  B E R E I T  ✓       │    ║  960×180, y=1640, grün
║  └──────────────────────────────┘    ║  (Toggle: "BEREIT" ↔ "NOCH NICHT")
║  START kommt vom BILDSCHIRM ⓘ         ║  22 px, y=1850
╚══════════════════════════════════════╝
```

### Bedienelemente (exakt)

| Element | Bedienung | Zustände |
|---------|-----------|----------|
| **Kopf** | Eigener **Slot** (`S2`), **Name** (`MIA`, antippen = umbenennen, max 12 Zeichen), eigene **Farbe** (`PINK #FF5D8F`), WLAN-Balken, `✕` (Couch-Modus verlassen → Abschnitt 5) | Standard / Hover(Tap) / Offline(rot) |
| **Info-Block** | `KARTE: …`, `MODUS: …`, `SCHWIERIGKEIT: …` — **nur lesen**, spiegelt den Live-State (A3 sichtbar) | Aktuell / Update-Blitz (200 ms gelber Flash bei Sync) |
| **Live-Hinweis** | Wie Bildschirm, 4 s: wer zuletzt geändert hat | Ein / Aus |
| **Mini-Status** | `3 / 4 SPIELER · 2 BEREIT` — kein Ersatz für die Spielerkarten, nur Orientierung | Ok / Warten |
| **MODUS umschalten** | 3 große Tap-Ziele **320 × 150 px**, EIN Tap wählt direkt (kein Dropdown, kein Bestätigen). Optional: Wisch-Geste über die Reihe = zyklisch weiter | Standard / **Gewählt** (`#FFD23F`) / Gesperrt |
| **SCHWIERIGKEIT umschalten** | identisch, 3 Ziele **320 × 150 px** | wie oben |
| **BEREIT** | Großer Toggle **960 × 180 px**: `● BEREIT ✓` (grün) ↔ `○ NOCH NICHT BEREIT` (grau). Haptischer Tap (`vibrate 15 ms`, AA7) | Bereit / Nicht bereit / Gesperrt |
| **Fußnote** | `START kommt vom BILDSCHIRM ⓘ` — verhindert tippen-ins-Leere auf START | — |

### Warum reduziert (Daumen-Zonen, begründet)

1. **Ein-Hand-Bedienung:** Gerät liegt auf der Couch in einer Hand; der Daumen erreicht zuverlässig nur **y = 1150…1860** und **x = 60…1020**. Alle 7 Interaktionsziele liegen dort, Mindestziel **150 px** (≫ 44 px Mindest-Touch, ≫ 9 mm).
2. **Keine Welt, kein HUD-Durcheinander:** Das Handy ist Controller; Lobby und Spiel-HUD würden sich überlagern. Die Lobby ersetzt das HUD **nur** im Lobby-Zustand, danach Joystick + Feuerknopf (Ist-Zustand bleibt).
3. **Keine Karten-Vorschau (AA4):** 560 × 200 px Miniatur wäre auf 1080 px Breite unlesbar und lenkt vom Daumen ab. Karte bleibt *sichtbar als Text*, Wahl bleibt am großen Schirm.
4. **Keine 4 Spielerkarten:** Zu klein für Slot+Name+Farbe+Bereit; stattdessen 1 kompakte Statuszeile. Die vollständige Übersicht ist Aufgabe des Bildschirms (Abschnitt 2).
5. **Kein START:** Würde die "Start-Bestätigung" (A1) verwässern und zu Race-Klicks führen. Stattdessen expliziter Hinweis.
6. **Direkt-Tap statt Dropdown:** Jeder zusätzliche Tap kostet Aufmerksamkeit, während alle zuschauen; "letzte Änderung gewinnt" (Abschnitt 4) macht eine Bestätigung ohnehin hinfällig.

---

## 4. Live-Sync-Mechanik

**Grundlage (Ist-Zustand, wird nicht geändert):** `net/mp/mp_net.gd` — ENet, Port **7777**, Host = Bildschirm, Snapshots **~20/s (50 ms)** an Slots 2–4. Die Lobby hängt sich als **zusätzlicher State-Kanal** in diesen Snapshot ein; es braucht kein zweites Netz-Protokoll.

### 4.1 Der Lobby-State (einzige Wahrheit = Host)

```
lobby_state = {
  phase        : "LOBBY" | "COUNTDOWN" | "RUN" | "ENDE",
  map          : "HINTERHOF" | "LAGERHALLE" | "DACHGARTEN",   # AA4: nur Host
  mode         : "ENDLOS" | "RUNDEN" | "CHALLENGE",
  difficulty   : "LEICHT" | "NORMAL" | "HART",
  rev          : 17,              # monotoner Zähler, +1 pro angenommener Änderung
  last_field   : "mode",
  last_actor   : "S2 / MIA",
  last_ts_ms   : 1732530123456,    # HOST-Zeit, nicht Client-Uhr
  players[1..4]: { slot, name, color_hex, ready, connected }
}
```

### 4.2 Wer sendet was

| Sender | Nachricht | Ziel | Zuverlässigkeit |
|--------|-----------|------|-----------------|
| **Bildschirm (Host)** | `lobby_set(field, value)` — eigene Toggles + Kartenwahl | Host-intern (direkt, kein RPC nötig) | sofort |
| **Handy S2–S4** | `lobby_set(field ∈ {mode, difficulty, ready, name}, value)` | Host, `RPC reliable` | bestätigt |
| **Host** | `lobby_snapshot(lobby_state)` im 50-ms-Tick | **alle** Clients (Broadcast) | `unreliable` + Full-Sync bei Join |
| **Host** | `lobby_full_sync(lobby_state)` | genau 1 neu beitretendes Handy | `reliable`, vor erstem HUD-Snapshot |
| **Host** | `lobby_reject(reason="RUN_LOCKED")` | auslösendes Handy | `reliable` (Abschnitt 5) |

**Wichtig:** JEDES Gerät sendet Änderungen an **Modus UND Schwierigkeit** (A4). Der Host ist nur *Sequenzer*, nicht *Entscheider* — es gibt **kein Host-Veto** und **keinen festen "Gewinner"** unter den Geräten.

### 4.3 Darstellung (Latenz budgetiert)

1. **Optimistic UI (0 ms):** Das auslösende Gerät stellt seinen Toggle sofort auf GEWÄHLT, noch bevor die Bestätigung kommt. Bei `lobby_reject` wird innerhalb 120 ms zurückgerollt + Hinweis.
2. **Alle anderen (≤ 50 ms):** Nächster Snapshot-Tick übernimmt den neuen State. Sichtbare Quittung = **200 ms gelber Flash** (`#FFD23F` @ 35 %) über dem geänderten Segment + **4 s Hinweiszeile** `ⓘ "Mia hat MODUS auf RUNDEN gestellt"` (Bildschirm UND jedes Handy).
3. **Sound:** kurzer "Blip" (880 Hz, 60 ms) pro fremder Änderung, eigener Tap = tiefer "Klack" (440 Hz) — unterscheidbar, Abschnitt 7.
4. **Kein Springen:** Der State wird als Ganzes übernommen; Toggle-Reihen animieren 120 ms `ease_out`, nicht hart umschalten.

### 4.4 Konfliktregel — "letzte Änderung gewinnt" (vom Nutzer festgelegt)

Zwei Handys drücken innerhalb derselben 50 ms unterschiedliche Modi. Entscheidung **ausschließlich auf dem Host**, deterministisch, ohne Veto:

```
annehmen(req):
  if phase != "LOBBY":  → reject("RUN_LOCKED")
  if req.field unverändert: → verwerfen (kein rev)
  rev += 1
  setze feld, last_actor, last_ts_ms = host_time()
  broadcast()
```

- **Ordnung:** `rev` (monoton, Host-vergeben) → bei Gleichstand `last_ts_ms` (Host-Uhr, **nie** Client-Uhr, AA6) → bei weiterem Gleichstand `slot` als Tiebreaker (nur intern, nie als "Vorrang" sichtbar).
- **Kein Gerät hat Vorrang.** Der Wert, der als letztes beim Host ankommt und angenommen wird, gilt für **alle** — inklusive dem Bildschirm, der seine eigene Wahl ebenso überschrieben bekommt.
- **Verlierer-Feedback:** Das unterlegene Handy sieht **keinen Fehler**, sondern den 200-ms-Flash + `ⓘ "Mia war schneller — MODUS = RUNDEN"`. Kein "Du hast verloren", kein Veto-Dialog (vom Nutzer ausgeschlossen).
- **Kein Undo-Haufen:** Es wird nur der aktuelle State gehalten; `rev` dient zusätzlich dazu, verspätete Snapshots zu verwerfen (`if incoming.rev <= current.rev: ignore`).

### 4.5 Rate-Limit / Debounce (gegen Tap-Spam & Flackern)

| Maßnahme | Wert | Zweck |
|----------|------|-------|
| **Trailing-Edge-Debounce** je Feld & Gerät | **250 ms** | 5 schnelle Taps auf MODUS → nur der letzte Wert wird gesendet; verhindert 5 Snapshots in 250 ms |
| **Token-Bucket** pro Gerät | 4 Tokens, Refill **2/s** | Dauer-Spammen (z. B. Wisch-Geste) wird auf 2 Änderungen/s gedeckelt |
| **Snapshot-Bündelung** | 1 State-Diff pro **50-ms-Tick** | Mehrere Felder (Modus + Schwierigkeit) kommen gemeinsam, nie halb |
| **Bereit-Entprellung** | **400 ms** | Verhindert versehentliches Doppel-Toggeln des großen BEREIT-Buttons |
| **Name-Debounce** | **600 ms** nach letztem Zeichen | Umbenennen sendet nicht pro Tastendruck |
| **Hinweiszeile** | 4 s, bei neuer Änderung **ersetzen**, nicht stapeln | Max. 1 Banner pro Screen |

Überschüssige Taps werden **nicht** mit Fehlermeldung bestraft, sondern still zum letzten Wert zusammengefasst; nur bei `RUN_LOCKED` gibt es den Sperr-Hinweis.

### 4.6 Was ein neu beitretendes Handy sieht

1. ENet-Connect → Host vergibt nächsten freien **Slot 2..4** + feste **Farbe** (S2 Pink, S3 Cyan, S4 Violett).
2. **`lobby_full_sync` (reliable)** **vor** dem ersten Welt-/HUD-Snapshot. Das Handy öffnet **sofort die reduzierte Lobby**, nicht das HUD.
3. Es übernimmt: aktuelle **Karte, Modus, Schwierigkeit** (inkl. `rev`, `last_actor`), alle Spieler mit Slot/Name/Farbe/Bereit, `phase`.
4. **Die Einstellungen werden durch den Join NICHT zurückgesetzt** — der neue Spieler tritt dem bestehenden Konsens bei, statt ihn zu überschreiben (sonst wäre "letzte Änderung" faktisch "letzter Join").
5. Eigener Zustand: `name = Gerätename` (editierbar), `ready = false`, Header `● S3 · CYAN #4CC9F0`.
6. Onboarding-Toast (3 s): `Willkommen, S3! Du bist CYAN. Stell MODUS/SCHWIERIGKEIT mit um und tippe BEREIT.` (Abschnitt 7).
7. Alle anderen sehen die neue Spielerkarte mit **120 ms Einflug-Animation** von rechts + `ⓘ "S3 ist beigetreten"`.
8. **Reconnect:** 2 s `⏳ verbindet…` (Slot bleibt, Karte grau), nach 5 s `FREI` und `ready = false`; bei Rückkehr innerhalb 5 s wird Slot + Name + Farbe wiederhergestellt, `ready` bleibt verworfen (Sicherheit gegen "Geister-Bereit").

---

## 5. Modus-Wechsel

Es gibt **zwei verschiedene Wechsel**, die nicht verwechselt werden dürfen:

| | **A) Rollen-Wechsel** | **B) Spielmodus-Wechsel** |
|---|---|---|
| Was | Wer ist BILDSCHIRM (Host, Slot 1) und wer ist SPIELER (Handy, Slot 2–4) | `ENDLOS ↔ RUNDEN ↔ CHALLENGE` (+ Schwierigkeit) |
| Wann | Nur **zwischen** Runden, in der Lobby | Nur in `phase = LOBBY` |
| Wie oft | Selten, bewusst, mit Bestätigung | Oft, 1 Tap, live (Abschnitt 4) |
| Sperre bei Runde | Hart | Hart |

### 5.1 Rollen-Wechsel (BILDSCHIRM ↔ SPIELER)

**Ausgangslage (Ist):** Der Screen "WER SPIELT? (SPIELER / BILDSCHIRM)" erscheint bei **jedem Start**. Das ist zu oft.

**Soll:**
1. Der Rollen-Screen erscheint **genau einmal** beim ersten App-Start einer Installation. Die Wahl wird in `user://couch_role.cfg` persistiert (AA: kein Code geändert, nur Design-Vorgabe).
2. Danach landet der Start direkt auf der Kachel (Abschnitt 6) → Lobby. **Kein Rollen-Screen vor jeder Runde** (A1 verlangt die Lobby, nicht den Rollen-Screen).
3. **Wechsel in der Lobby:** Kopfleiste `✕` → kleiner Dialog **"ROLLE WECHSELN"** (480 × 260 px, zentriert):
   - `◀ BILDSCHIRM (Host)` / `SPIELER (Handy) ▶`
   - Hinweistext: `Rollenwechsel beendet die Sitzung. Alle Handys müssen neu verbinden.`
   - Buttons: `ABBRECHEN` (grau) / `WECHSELN` (gelb, 2. Tap = Bestätigung, 300 ms Entprellung).
4. **Folge beim Wechsel:** Host sendet `session_close(reason="ROLE_SWITCH")` an alle → Handys zeigen 2 s `Bildschirm hat die Rolle gewechselt — neu verbinden…` → Rückfall auf den Rollen-Screen → neue Sitzung mit neuem Host. Slot-/Farbzuordnung wird **neu vergeben**, Einstellungen (Modus/Schwierigkeit/Karte) bleiben als **Vorschlag** erhalten (nicht als Zwang).
5. **Warum mit Bestätigung:** Ein versehentlicher Rollen-Tap würde sonst alle 3 Handys trennen — das ist der einzige destruktive Wechsel im gesamten Couch-Flow.

**Während laufender Runde:** `✕` ist ausgeblendet; Stattdessen erscheint im Pause-Overlay `⏸` der Eintrag `ROLLE WECHSELN (nach der Runde)` ausgegraut mit Tooltip `🔒 Nicht während einer Runde. Beende die Runde zuerst.`

### 5.2 Spielmodus-Wechsel (A4 + Nutzer-Entscheid)

- **JEDES** Gerät: 1 Tap auf `ENDLOS / RUNDEN / CHALLENGE` bzw. `LEICHT / NORMAL / HART` (Abschnitte 2 & 3).
- Sofortige Live-Sync, **letzte Änderung gewinnt**, **kein Host-Veto** (Abschnitt 4.4).
- Der gewechselte Modus wird sofort in der **Karten-Vorschau** mitgedacht: `RUNDEN` zeigt z. B. kleines Badge `≈ 5 Runden`, `CHALLENGE` zeigt `1 Leben · 3 Wellen` (AA8: Beispielwerte, austauschbar), `ENDLOS` zeigt `∞`. Badge 160 × 40 px, amber `#FFB703`, 20 px.
- **Kein Neustart der Lobby** durch Modus-Wechsel; `rev` steigt, Spieler/Bereit bleiben erhalten.
- **AA8 (gekennzeichnet):** Modus-Beschreibungen sind Platzhalter-Texte für die Vorschau; konkrete Regelwerte liegen bei der Spiel-Logik, nicht im UI-Konzept.

### 5.3 Sperre / Hinweis bei laufender Runde

Sobald `phase → COUNTDOWN` (START gedrückt), greift die Sperre:

| Element | Verhalten | Hinweis (exakt) |
|---------|-----------|-----------------|
| MODUS-/SCHWIERIGKEIT-Toggles (Bildschirm) | `GESPERRT`: grau `#3A3F4B`, Outline 3 px, 60 % Alpha, Pointer `not-allowed`, kein Hover | `🔒 Einstellungen gesperrt, solange die Runde läuft.` |
| Dieselben Toggles (Handy) | identisch gesperrt, kein Tap-Feedback | `🔒 Läuft — nach der Runde wieder änderbar` |
| BEREIT-Button (Handy) | gesperrt, Label `● BEREIT` bleibt grün (Zustand eingefroren) | — |
| Karten-Pager | gesperrt | — |
| `lobby_set`-RPC | Host antwortet `lobby_reject("RUN_LOCKED")` (Abschnitt 4.2) | Toast 2,5 s: `Zu spät — die Runde läuft!` + kurzer Buzz (30 ms) |
| `✕` / Rollen-Wechsel | ausgeblendet | s. 5.1 |

**Aufhebung:** Nach `phase → ENDE` erscheint automatisch **wieder die Lobby vor JEDER Runde** (A1) — mit denselben Spielern, denselben Einstellungen, aber `ready = false` für alle Handys (Bildschirm bleibt bereit). Ergebnis-Screen (3 s) → Lobby. Damit ist der Kreis "Lobby → Start → Runde → Lobby" geschlossen, ohne dass jemand "nochmal" tippen muss.

### 5.4 Couch-Modus verlassen

Drei Wege, alle mit klarem Ziel:

1. **Handy `✕` (Kopf, Abschnitt 3):** `session_leave(slot)` → nur dieses Handy trennt. Slot wird `FREI`, `ready = false`, andere sehen `ⓘ "S2 hat die Couch verlassen"`. Die Lobby läuft weiter (Host bleibt). Handy landet auf Rollen-Screen.
2. **Bildschirm `✕` (Kopfleiste, Abschnitt 2):** Lobby schließen → zurück zur Startkachel, **Sitzung bleibt offen** (Handys bleiben in Lobby, sehen `ⓘ "Bildschirm ist im Menü"`). Wiedereintritt per Kachel ohne Reconnect. Das ist der harmlose Weg.
3. **Bildschirm `SITZUNG BEENDEN`** (kleiner Textlink 20 px, links in der Fußzeile, `x=200, y=930`): `session_close(reason="HOST_EXIT")` → **alle** trennen, Host-ENet auf Port 7777 schließen, Handys zeigen `Die Couch-Session wurde beendet.` + Button `ZURÜCK`. Bestätigungsdialog 400 × 200 px (`Wirklich alle trennen?`), damit ein Tippfehler nicht die ganze Couch kickt.

**AA9 (gekennzeichnet):** "Couch-Modus verlassen" bedeutet hier immer *diese WLAN-Sitzung*, nicht *Deinstallation/App-Exit*; Solo/Internet bleiben wie vom Brief ausgeschlossen.

---

## 6. Startkachel-Umbenennung (A6)

### Konkreter neuer Text

> **„COUCH SPIELEN"**
> Unterzeile (20 px): **„1 Bildschirm · bis zu 4 Handys"**

**Alt:** `LAN SPIEL` → **Neu:** `COUCH SPIELEN`

### Warum nicht „MEHRSPIELER" / „BILDSCHIRMPLAY" (Brief-Beispiele geprüft)

| Kandidat | Problem | Entscheidung |
|----------|---------|--------------|
| `LAN SPIEL` (Ist) | Klingt nach Technik/Port/IP; der Spieler will Couch, nicht Netzwerk. Passt auch nicht, weil Handys sich per WLAN verbinden und der Host unsichtbar ist. | ❌ ersetzen |
| `MEHRSPIELER` | Zu generisch, weckt Internet-/Online-Erwartung — vom Brief explizit ausgeschlossen. | ❌ |
| `BILDSCHIRMPLAY` | Denglisch, schwer lesbar, beschreibt die Rolle statt das Erlebnis. | ❌ |
| **`COUCH SPIELEN`** | Benennt das **Erlebnis** (gemeinsam auf der Couch), impliziert den einen Bildschirm, ist kurz (13 Zeichen), komplett deutsch, passt zur Comic-Tonalität. | ✅ |

**Begründung:** Die Kachel ist der erste Satz, den der Spieler nach dem Rollen-Screen liest. Sie muss *wen* (wir) und *wo* (Couch) sagen, nicht *wie* (LAN/ENet/Port 7777). Die Unterzeile beantwortet sofort die häufigste Frage („wie viele Handys?") und macht das Onboarding (Abschnitt 7) vorweg. `MEHRSPIELER` bleibt als **Kategorie-Label** über der Kachel erhalten (`MEHRSPIELER · LOKAL`, 22 px, `#8A93A6`), damit die Einordnung im Menü nicht verloren geht.

### Icon (konkret, renderbar)

- **Datei:** `res://assets/ui/icon_couch.svg` (Vektor, 128 × 128 px Viewport), Kachel-Icon gerendert **96 × 96 px** bei `x=48, y=36` innerhalb der Kachel.
- **Motiv:** Stilisierte **Couch** (dicke schwarze Outline 6 px `#12131A`, Füll `#FFD23F`), darauf **ein großer Bildschirm** (Rectangle 52 × 34 px, Füll `#4CC9F0`, Outline 4 px) und **drei kleine Handy-Silhouetten** (je 12 × 20 px, Füll `#FF5D8F` / `#4CC9F0` / `#9B5DE5`, 3 px Outline) davor in einer Reihe — also die reale Couch-Situation als Piktogramm.
- **Comic-Details:** 2 kurze „Action-Linien" (3 px, `#FFD23F`) links/rechts vom Bildschirm, harter Schlagschatten 4 px / +4 px (`#000000` @ 50 %), **kein** Gradient.
- **Zustände:** Standard (wie oben) / Hover (Icon skaliert 1.06, 120 ms `ease_out`, Couch-Füll → `#FFE27A`) / Gewählt-Fokus (2 px gelber Glow außen) / Gesperrt (60 % Alpha, Graustufen) — konsistent mit Abschnitt 8.

### Kachel-Spezifikation (Zahlen)

| Eigenschaft | Wert |
|-------------|------|
| Kachel | **480 × 200 px**, Radius 16 px, Outline 5 px `#12131A` |
| Position (Startmenü, 1920×1080) | `x=720, y=430` (zentriert) |
| Füll | `#1B1F2A`, Hover `#242A38` |
| Icon | 96 × 96 px @ `x=48, y=36` (relativ zur Kachel) |
| Haupttext | `COUCH SPIELEN`, **44 px** Comic-Bold, `#FFFFFF`, @ `x=168, y=58` |
| Unterzeile | `1 Bildschirm · bis zu 4 Handys`, **20 px**, `#8A93A6`, @ `x=168, y=118` |
| Kategorie-Label | `MEHRSPIELER · LOKAL`, **22 px**, `#8A93A6`, @ `x=720, y=396` (über der Kachel) |
| Tap/Ziel | Gesamte Kachel klickbar; Sound „Klack" 440 Hz / 60 ms |
| Folge | Öffnet **Lobby vor JEDER Runde** (A1) — nie direkt das Spiel |

**AA10 (gekennzeichnet):** Icon-Pfade und Asset-Namen sind Design-Vorgaben, keine vorhandenen Dateien; `pages/` / `overlays/`-Struktur aus dem Ist-Zustand bleibt unangetastet (Brief: keine Code-Änderung).

---

## 7. Kreative UX-Ideen (7 Ideen, je mit Begründung + Zahlen)

| # | Idee | Ausführung (Zahlen) | Begründung |
|---|------|---------------------|------------|
| **1** | **„Einflug"-Animation der Spielerkarten** | Beim Öffnen der Lobby fliegen S1–S4 gestaffelt um **80 ms** von `y+40 px`, Alpha 0→1 in **180 ms**, `ease_out_back` (Overshoot 1.08). Neue Spieler: Einflug von rechts (**120 ms**, Abschnitt 4.6). | Vier Karten, die gleichzeitig erscheinen, wirken wie eine Tabelle. Die Staffelung macht **Belegung sichtbar** und gibt dem Blick eine Leserichtung links→rechts = Slot 1→4. Comic-Overshoot passt zur Tonalität. |
| **2** | **Zwei-Ton-Sound-System** | Eigener Tap = „Klack" **440 Hz / 60 ms**; fremde Live-Änderung = „Blip" **880 Hz / 60 ms**, Lautstärke −6 dB; BEREIT = aufsteigender Zweiklang **660→880 Hz / 140 ms**; Sperr-Reject = Buzz **120 Hz / 30 ms**. Alle mit **15 ms Haptik** auf dem Handy. | Ohne Blick aufs Handy hörbar, **wer** gerade etwas geändert hat (ich vs. die anderen). Verhindert das „hat mein Tap funktioniert?"-Rätsel und macht „letzte Änderung gewinnt" akustisch nachvollziehbar statt verwirrend. |
| **3** | **Durchgehender Farbcode** | Slot-Farbe (`#FFD23F`/`#FF5D8F`/`#4CC9F0`/`#9B5DE5`) wandert durch **alle** Ebenen: Spielerkarte → Handy-Kopf (8 px Balken) → Ready-Punkt-Ring → Spiel-HUD-Spielermarker → Treffer-Blitz. Zusätzlich **Bereit-Punkt** ⌀ 22 px mit 3 px Ring in der Slotfarbe, innen `#3DDC84`. | Ein farbiges Token pro Person ersetzt Namenslesen auf 3 m TV-Abstand. Wer auf der Couch „Ich bin Pink!" ruft, findet sich im UI sofort wieder — wichtig, weil 4 Leute gleichzeitig auf denselben Schirm schauen. |
| **4** | **Handy-Onboarding ohne Textwand** | Beim ersten Verbinden: **3 s** Toast `Willkommen, S3! Du bist CYAN.` + **eine** pulsierende gelbe Outline (2 px, `#FFD23F`, 1 Hz, 3 Pulse) um den **BEREIT**-Button + QR-loser Kurzcode `COUCH-4B7` in der Statuszeile des Bildschirms (Abschnitt 2). WLAN/Port 7777/IP-Eingabe bleibt im bestehenden LAN-Panel, wird aber **nur bei Fehler** eingeblendet. | Die größte Couch-Hürde ist „wie komm ich rein?". Statt technischer Anleitung zeigt das UI **genau eine** nächste Aktion (BEREIT). Der Kurzcode gibt dem Gast Sicherheit, im richtigen Netz zu sein, ohne IP tippen zu müssen. |
| **5** | **Leer- & Fehlerzustände mit Haltung** | Leer (0 Handys): Spielerkarten S2–S4 gestrichelt (`#5A6070`, 3 px Dash), Text `FREI — Handy verbindet sich…`, Status `Noch keine Handys verbunden — Code: COUCH-4B7`, **kein** roter Fehler. Fehler WLAN: Kopf-Balken → `#FF4D4D`, Text `Kein WLAN? Prüfe, dass alle im selben Netz sind.` Host weg: Overlay `Verbindung zum Bildschirm verloren · Neuer Versuch 3…2…1` mit **Auto-Reconnect 3 Versuche à 2 s**. Reconnect: 2 s `⏳ verbindet…`, 5 s → `FREI` (Abschnitt 4.6). | Ein leerer Slot ist **kein Fehler**, sondern Einladung — falsche rote Alarme erzeugen Stress auf der Couch. Trennung „Leer = wartend (grau/amber)" / „Fehler = rot" / „Host weg = automatisch heilen" hält die Lobby ruhig. |
| **6** | **„Bereit"-Feedback als Wellen-Schlag** | Tap BEREIT: Button füllt sich von unten in **220 ms** mit `#3DDC84`, Ready-Punkt skaliert **1.0 → 1.25 → 1.0** in 260 ms, **Ringwelle** (⌀ 22→180 px, 400 ms, Alpha 0.6→0) in der eigenen Slotfarbe; auf dem **Bildschirm** springt dieselbe Karte 6 px hoch (180 ms) + Statuszeile zählt live `2 von 2 bereit`. Bei allen bereit: START pulsiert 1× (1.04, 300 ms) + `● Alle bereit — START drücken!`. | Bereitschaft ist der einzige Zustand, den **alle** sehen müssen, damit START sinnvoll ist. Die Welle ist auf 3 m Entfernung erkennbar und quittiert den Tap doppelt (Handy + TV) — ohne dass jemand „Ich bin bereit!" rufen muss. |
| **7** | **3-2-1-Countdown als Comic-Panel** | Nach START: Vollbild-Overlay `#0D0F14` @ 70 %, drei Ziffern **220 px** Comic-Bold, je **700 ms**, pro Ziffer `scale 1.4→1.0` + 5 px schwarze Outline + Slotfarben-Rand wechselnd (S1→S2→S3). Zifferntexte `3` / `2` / `1` / `LOS!` (`#FFD23F`, 260 px, 500 ms). Sound: 3 × 660 Hz/80 ms, `LOS!` = 990 Hz/200 ms. Danach `phase → RUN`, Handy wechselt **hart** (kein Fade) zu HUD + Joystick + Feuerknopf (Ist-Zustand). | Verhindert den „ich war noch am Einstellen"-Start und gibt allen 4 Geräten denselben Takt. Der harte Schnitt Lobby→HUD markiert klar, dass jetzt **Sperre** gilt (Abschnitt 5.3) — ein Fade würde die Grenze verwischen. |

**Zusätzliche Micro-Idee (in 7 enthalten, nicht separat gezählt):** Modus-Badge in der Karten-Vorschau (`∞` / `≈ 5 Runden` / `1 Leben · 3 Wellen`, 160 × 40 px, `#FFB703`) macht den Spielmodus-Wechsel (Abschnitt 5.2) **bildhaft** statt nur Text — nach demselben Prinzip wie Idee 3.

---

## 8. LAYOUT-SPEZIFIKATION mit ZAHLEN (renderbar)

> Alle Werte = **Pixel** auf der Referenz-Auflösung. Prozent = Anteil der jeweiligen Fläche (für `anchor`/`stretch_mode = canvas_items`, AA1/AA2). Koordinaten sind **absolut, links oben = (0,0)**. Es gibt **keine** „ca."-Werte: jede Kante ist bestimmt.

### 8.0 Globale Design-Tokens

| Token | Wert | Verwendung |
|-------|------|------------|
| `BG_WORLD` | `#0D0F14` | Abgedunkelte Welt / Handy-Vollfläche |
| `BG_PANEL` | `#1B1F2A` | Lobby-Panel, Kachel, Boxen |
| `BG_PANEL_HOVER` | `#242A38` | Hover-Flächen |
| `INK` | `#12131A` | Outline (5–6 px), Text auf Gelb |
| `ACCENT` | `#FFD23F` | Gelb: Rahmen, Gewählt, Icon, Akzente |
| `ACCENT_LIGHT` | `#FFE27A` | Hover-Gelb |
| `GREEN` | `#3DDC84` | BEREIT, START, Ok-Status |
| `AMBER` | `#FFB703` | Warten, Modus-Badge |
| `RED` | `#FF4D4D` | Fehler / Offline |
| `GREY` | `#5A6070` | Frei / Nicht-bereit / gestrichelt |
| `GREY_LOCK` | `#3A3F4B` | Gesperrt |
| `TEXT` | `#FFFFFF` | Primärtext |
| `TEXT_DIM` | `#8A93A6` | Labels, Unterzeilen, Kategorie |
| `S1`…`S4` | `#FFD23F` / `#FF5D8F` / `#4CC9F0` / `#9B5DE5` | Slot-Farbcode (Idee 3) |
| **Font** | Comic-Bold (Display) + Comic-Regular (Body), Fallback `sans-serif` | — |
| **Typo-Skala** | 18 / 20 / 22 / 24 / 26 / 28 / 32 / 36 / 40 / 44 / 220 px | Hex-Text → Countdown-Ziffer |
| **Raster** | 8 px Grid; Padding 40 px (Bildschirm) / 40 px (Handy); Gap 24 px | — |
| **Rahmen** | Outline 5–6 px `INK`, Innenstrich 3 px `ACCENT`, Radius 16–18 px, Schlagschatten 10 px / +14 px `#000000`@55 % | Comic-Look, **kein** Gradient |

### 8.1 BILDSCHIRM-LOBBY — 1920 × 1080 px (16:9)

**Fläche:** Full-Canvas-Dimmer `#0D0F14`@82 % (1920×1080). **Panel:** `x=160 (8,33 %)`, `y=90 (8,33 %)`, `w=1600 (83,33 %)`, `h=900 (83,33 %)` → rechte Kante 1760, untere Kante 990. Innenfläche mit 40 px Padding: **x=200..1720 (1520 px), y=130..950**.

| # | Element | x | y | w × h | Schrift | Farbe / Zustand |
|---|---------|---|---|-------|---------|-----------------|
| 8.1.1 | Panel-Rahmen | 160 | 90 | 1600 × 900 | — | `BG_PANEL`, 6 px `INK`, 3 px `ACCENT`, r=18, Schatten 10/+14 |
| 8.1.2 | Kopfleiste | 200 | 130 | 1520 × 88 | — | `BG_PANEL`, unten 3 px `ACCENT`@40 % |
| 8.1.3 | Titel `COUCH-LOBBY` | 200 | 152 | 520 × 48 | **44 px** Bold | `TEXT`; linker Akzentbalken 8 × 48 `ACCENT` @ x=200 |
| 8.1.4 | Zähler `RUNDE 1 / 4 BELEGT` | 1480 | 158 | 200 × 32 | **24 px** | `TEXT_DIM`, rechtsbündig |
| 8.1.5 | `✕` Schließen | 1680 | 150 | 48 × 48 | 32 px | `TEXT_DIM` / Hover `ACCENT` / Runde: ausgeblendet |
| 8.1.6 | Label `SPIELER` | 200 | 240 | 200 × 26 | **22 px** | `TEXT_DIM`, Letterspacing 2 px |
| 8.1.7 | **Spielerkarte S1** | **220** | **274** | **352 × 210** | — | `BG_PANEL`, 5 px `INK`, r=16; Farbbalken 8 px `S1` |
| 8.1.8 | **Spielerkarte S2** | **596** | **274** | **352 × 210** | — | wie oben, `S2` |
| 8.1.9 | **Spielerkarte S3** | **972** | **274** | **352 × 210** | — | wie oben, `S3` |
| 8.1.10 | **Spielerkarte S4** | **1348** | **274** | **352 × 210** | — | wie oben, `S4` · **Gap = 24 px**, Gesamtbreite 1480 px, zentriert in 1520 px |
| 8.1.11 | Slot-Badge (je Karte) | kx+16 | ky+16 | 44 × 28 | **20 px** Bold | `ACCENT`-Füll, Text `INK`, r=8 |
| 8.1.12 | Name (je Karte) | kx+16 | ky+62 | 320 × 40 | **32 px** Bold | `TEXT` / Frei = `FREI` in `TEXT_DIM` |
| 8.1.13 | Farbbalken + Hex | kx+16 | ky+118 | 320 × 8 / 18 px | **18 px** | Slotfarbe; Hex-Text `TEXT_DIM` @ ky+132 |
| 8.1.14 | Bereit-Punkt + Label | kx+16 / kx+48 | ky+168 | ⌀ 22 / 240 × 24 | **20 px** | `● GREEN` + `BEREIT` / `○ GREY` + `WARTET…` |
| 8.1.15 | Label `KARTE` | 200 | 500 | 200 × 26 | **22 px** | `TEXT_DIM` |
| 8.1.16 | Label `EINSTELLUNGEN` | 840 | 500 | 400 × 26 | **22 px** | `TEXT_DIM` + `↓ jeder darf umstellen` 20 px |
| 8.1.17 | Karten-Box | 200 | 538 | 600 × 300 | — | `BG_PANEL`, 5 px `INK`, r=16 |
| 8.1.18 | Kartenname `HINTERHOF` | 220 | 554 | 360 × 34 | **28 px** Bold | `TEXT` |
| 8.1.19 | Modus-Badge (`∞` / `≈ 5 Runden` / `1 Leben · 3 Wellen`) | 600 | 550 | 160 × 40 | **20 px** | `AMBER`, r=8, Text `INK` |
| 8.1.20 | **Karten-Vorschau** | 220 | 592 | **560 × 200** | — | Topdown-Miniatur, 3 px `ACCENT` wenn Gewählt |
| 8.1.21 | Pager `‹ HINTERHOF ›` | 220 | 800 | 560 × 30 | 22 px | `TEXT_DIM` / Hover `ACCENT` / Gesperrt `GREY_LOCK` |
| 8.1.22 | Einstell-Box | 840 | 538 | 880 × 300 | — | `BG_PANEL`, 5 px `INK`, r=16 |
| 8.1.23 | Label `MODUS` | 864 | 554 | 200 × 26 | **22 px** | `TEXT_DIM` |
| 8.1.24 | MODUS-Segmente `ENDLOS` / `RUNDEN` / `CHALLENGE` | **980 / 1204 / 1428** | **586** | je **200 × 64**, Gap 24 | **24 px** Bold | `BG_PANEL_HOVER` / **Gewählt = `ACCENT` + Text `INK`** / Gesperrt `GREY_LOCK`@60 % |
| 8.1.25 | Label `SCHWIERIGKEIT` | 864 | 678 | 300 × 26 | **22 px** | `TEXT_DIM` |
| 8.1.26 | SCHWIERIGKEIT-Segmente `LEICHT` / `NORMAL` / `HART` | **980 / 1204 / 1428** | **710** | je **200 × 64**, Gap 24 | **24 px** Bold | wie 8.1.24 |
| 8.1.27 | Live-Hinweis `ⓘ "Mia hat MODUS auf RUNDEN gestellt"` | 864 | 794 | 832 × 32 | **20 px** | `AMBER`; 4 s, 200 ms `ACCENT`@35 % Flash |
| 8.1.28 | Statuszeile | 200 | 850 | 1520 × 32 | **22 px** | `GREEN` (ok) / `AMBER` (warten) / `RED` (fehler) |
| 8.1.29 | `SITZUNG BEENDEN` (Textlink) | 200 | 930 | 260 × 26 | **20 px** | `TEXT_DIM`, unterstrichen |
| 8.1.30 | **START-Button `▶ START`** | **1400** | **898** | **320 × 88** | **40 px** Bold | `GREEN`, 5 px `INK`, r=16; Text `INK`; Hover `#5BE89B`; **Gesperrt = `GREY_LOCK` + `START — alle müssen bereit sein`** |

**Abstände (Bildschirm):** Kopfleiste→Karten 56 px · Karten→Labels 16 px · Labels→Boxen 12 px · Box-Unterkante 838 → Status 12 px · Status→Footer 16 px · Panel-Unterkante 990 → START-Unterkante 986 = 4 px Respektabstand.

### 8.2 HANDY-LOBBY — 1080 × 1920 px (9:16, Porträt)

**Fläche:** Vollfläche `BG_WORLD` 1080 × 1920. Safe-Area **oben 44 px / unten 34 px** → nutzbar `y=44..1886`. Seiten-Padding **40 px** → Inhalt `x=40..1040 (1000 px)`. **Daumen-Zone y=1150..1860 (37 % der Höhe)** enthält 100 % der Interaktionen.

| # | Element | x | y | w × h | Schrift | Farbe / Zustand |
|---|---------|---|---|-------|---------|-----------------|
| 8.2.1 | Kopfzeile | 40 | 44 | 1000 × 110 | — | 8 px Balken in eigener Slotfarbe unten |
| 8.2.2 | Slot + Name `● S2 MIA` | 60 | 62 | 420 × 44 | **32 px** Bold | `TEXT`; Punkt ⌀ 22 in `S2` |
| 8.2.3 | Farbe `PINK #FF5D8F` | 60 | 108 | 420 × 28 | **20 px** | Slotfarbe + `TEXT_DIM` |
| 8.2.4 | WLAN-Balken + `✕` | 840 / 980 | 62 | 120 × 44 / 48 × 48 | 24 px | `GREEN` / Offline `RED`; `✕` `TEXT_DIM` |
| 8.2.5 | Titel `C O U C H - L O B B Y` | 40 | 190 | 1000 × 44 | **36 px** Bold | `ACCENT`, zentriert, Letterspacing 4 px |
| 8.2.6 | Info-Box (3 Zeilen: `KARTE: HINTERHOF`, `MODUS: RUNDEN`, `SCHWIERIGKEIT: NORMAL`) | 40 | 260 | 1000 × 180 | **28 px** | `BG_PANEL`, 4 px `INK`, r=12, Zeilenhöhe 56 px; Update = 200 ms `ACCENT`@35 % Flash |
| 8.2.7 | Live-Hinweis `ⓘ …` | 40 | 470 | 1000 × 64 | **24 px** | `AMBER`, 4 s |
| 8.2.8 | Mini-Status `3 / 4 SPIELER · 2 BEREIT` | 40 | 980 | 1000 × 80 | **28 px** | `BG_PANEL`, r=12, `GREEN`-Punkt |
| 8.2.9 | Trennlinie `── DAUMEN-ZONE ──` | 40 | 1150 | 1000 × 2 | 20 px | `ACCENT`@40 % |
| 8.2.10 | Label `MODUS` | 40 | 1160 | 400 × 30 | **26 px** | `TEXT_DIM` |
| 8.2.11 | MODUS-Toggles `ENDLOS` / `RUNDEN` / `CHALLENGE` | **40 / 380 / 720** | **1200** | je **320 × 150**, Gap 20 | **28 px** Bold | `BG_PANEL_HOVER` / **Gewählt `ACCENT` + `INK` + Badge `GEWÄHLT` 20 px** / Gesperrt `GREY_LOCK`@60 % |
| 8.2.12 | Label `SCHWIERIGKEIT` | 40 | 1370 | 500 × 30 | **26 px** | `TEXT_DIM` |
| 8.2.13 | SCHWIERIGKEIT-Toggles `LEICHT` / `NORMAL` / `HART` | **40 / 380 / 720** | **1400** | je **320 × 150**, Gap 20 | **28 px** Bold | wie 8.2.11 |
| 8.2.14 | **BEREIT-Toggle `● BEREIT ✓`** | **60** | **1640** | **960 × 180** | **40 px** Bold | `GREEN`, 6 px `INK`, r=20 / Nicht bereit `GREY_LOCK` + `○ NOCH NICHT BEREIT` / Gesperrt 60 % Alpha |
| 8.2.15 | Fußnote `START kommt vom BILDSCHIRM ⓘ` | 40 | 1850 | 1000 × 28 | **22 px** | `TEXT_DIM`, zentriert |

**Abstände (Handy):** Kopf→Titel 36 px · Titel→Info 26 px · Info→Hinweis 30 px · Hinweis→Mini-Status 446 px (bewusster Weißraum = Blickfeld) · Mini-Status→Daumen-Zone 90 px · MODUS→SCHWIERIGKEIT 50 px · SCHWIERIGKEIT→BEREIT 90 px · BEREIT→Fußnote 30 px. **Jedes Tap-Ziel ≥ 150 px hoch, ≥ 320 px breit**, minimaler Abstand zwischen Zielen 20 px, Abstand zum Displayrand ≥ 40 px.

### 8.3 Zustands-Matrix (verbindlich für beide Flächen)

| Zustand | Füll | Outline | Text | Deckung / Bewegung | Trigger |
|---------|------|---------|------|--------------------|---------|
| **Standard** | `#1B1F2A` | 5 px `#12131A` | `#FFFFFF` | 100 %, r=16 | Ruhe |
| **Hover** | `#242A38` | 5 px `#FFD23F` | `#FFFFFF` | scale 1.02 / 120 ms `ease_out` | Maus / Fokus / Touch-Down |
| **Gewählt** | `#FFD23F` | 5 px `#12131A` | `#12131A` | 100 % + 2 px `ACCENT` Glow außen; Wechsel 120 ms | Aktiver Toggle / aktive Karte |
| **Bereit** | `#3DDC84` | 5 px `#12131A` | `#12131A` | ⌀ 22 Punkt + Ring 3 px in Slotfarbe; Welle ⌀22→180 px / 400 ms | `ready = true` |
| **Gesperrt** | `#3A3F4B` | 3 px `#5A6070` | `#8A93A6` | **60 % Alpha**, kein Hover, Pointer `not-allowed` | `phase ≠ LOBBY` / START ohne alle bereit |
| **Frei/Leer** | `#1B1F2A` | 3 px **gestrichelt** `#5A6070` | `#8A93A6` | 100 %, Text `FREI` | `connected = false` |
| **Fehler/Offline** | `#1B1F2A` | 5 px `#FF4D4D` | `#FF4D4D` | Toast 2,5 s | WLAN / Host weg |
| **Flash (Sync)** | `#FFD23F`@35 % | — | — | 200 ms Overlay über geändertem Segment | Fremde `lobby_set` |

**Kontrast-Check (gegen `BG_PANEL #1B1F2A`):** `TEXT #FFFFFF` = 15,8:1 · `ACCENT #FFD23F` = 11,2:1 · `GREEN #3DDC84` = 9,4:1 · `TEXT_DIM #8A93A6` = 5,1:1 — alle ≥ 4,5:1 (WCAG AA für die verwendeten Schriftgrößen).

### 8.4 FERTIGER TEXT-ZU-BILD-PROMPT — Bildschirm-Lobby (EN, copy-paste für qwen-image-3.0-pro)

```text
A flat vector UI mockup of a couch multiplayer game lobby screen, 16:9 aspect ratio,
1920x1080 composition, dark comic book style with bold yellow accents. Background:
almost-black charcoal #0D0F14 with a subtle halftone dot texture, dimmed game world
behind a centered rounded panel (1600x900) filled #1B1F2A with a thick 6px black
outline #12131A, a 3px inner yellow stroke #FFD23F, 18px corner radius and a hard
10px offset drop shadow. No gradients, no photorealism, no 3D, clean flat shapes,
crisp black ink outlines, comic bold sans-serif typography.

LAYOUT (top to bottom, centered panel):
- Header bar: large title "COUCH-LOBBY" in white 44px comic-bold at top-left with a
  short vertical yellow accent bar; at top-right a small counter "RUNDE 1 / 4 BELEGT"
  in muted grey and a close "X" icon. Thin yellow divider line below the header.

- Section label "SPIELER" in small grey caps. Directly below, a horizontal row of
  FOUR player cards, equal size, evenly spaced with 24px gaps, each with a thick
  black outline and a colored 8px top stripe: S1 yellow #FFD23F, S2 pink #FF5D8F,
  S3 cyan #4CC9F0, S4 violet #9B5DE5. Each card contains: a small rounded slot badge
  "S1" / "S2" / "S3" / "S4" in the top-left, a large player name in white (e.g.
  "BILDSCHIRM", "MIA"; empty slots show "FREI" in grey with a dashed border), the
  color hex code in small grey text, and at the bottom a round READY dot with label:
  a filled green #3DDC84 dot + "BEREIT" for ready players, a hollow grey dot +
  "WARTET…" for not-ready, and a hollow grey dot + "FREI" for empty slots. Show two
  connected ready players and two empty dashed slots.

- Two-column middle area. LEFT column = map preview: label "KARTE", a rounded box
  containing the readable German map name "HINTERHOF", a small top-down comic map
  thumbnail (flat geometric yard with crates and walls, cyan and yellow accents),
  a small amber badge "≈ 5 Runden", and a pager "‹ HINTERHOF ›" underneath.
  RIGHT column = settings box labeled "EINSTELLUNGEN": two rows of segmented toggle
  buttons. Row 1 label "MODUS" with three segments "ENDLOS", "RUNDEN", "CHALLENGE";
  row 2 label "SCHWIERIGKEIT" with three segments "LEICHT", "NORMAL", "HART".
  In each row exactly ONE segment is selected: solid yellow #FFD23F fill with black
  text, the others dark #242A38 with white text. Show "RUNDEN" and "NORMAL" selected.
  Below the toggles a small amber info line: "ⓘ Mia hat MODUS auf RUNDEN gestellt".

- Bottom status line in green: "● 2 von 2 belegten Slots bereit · Änderungen live für alle".
  Bottom-right: a large bright GREEN #3DDC84 button with thick black outline, 320x88,
  white/black bold label "▶ START" and a small play triangle. Bottom-left a tiny grey
  text link "SITZUNG BEENDEN".

All text must be legible, correctly spelled GERMAN labels (keep umlauts and the
capital ß-free spellings exactly as written above), high contrast, no gibberish text,
no lorem ipsum. Flat 2D vector UI, sharp edges, consistent 8px grid, even spacing,
comic panel framing, yellow accent color #FFD23F repeated on borders and selected
states, green #3DDC84 reserved for READY and START only.

NEGATIVE: photorealistic, 3D render, gradients, blurry text, misspelled German,
watermarks, extra UI windows, mobile phone mockups, screenshots of real games,
cluttered layout, more than four player cards, duplicated buttons, tiny illegible text.
```

**Render-Parameter (Vorschlag für das Bildmodell):** `aspect_ratio = 16:9`, `size = 1920x1080`, `style = flat vector / comic illustration`, `seed = 42`, `prompt_fidelity = high`, `negative_prompt` wie oben. **Hinweis:** Der Prompt erzeugt den *visuellen Entwurf*; die exakten Maße aus 8.1 / 8.3 bleiben die verbindliche Umsetzungsvorgabe für Godot — Abweichungen des Bildmodells in Pixelpositionen sind zugunsten der Tabelle zu korrigieren.

### 8.5 Kurzer Prompt — reduzierte Handy-Lobby (optional, 9:16)

```text
Flat vector UI mockup, dark comic style, yellow accents, 9:16 portrait 1080x1920,
single phone screen filled #0D0F14, thick black outlines, no gradients. Top header:
"● S2 MIA" with pink #FF5D8F dot, color text "PINK #FF5D8F", WLAN bars and a close X.
Centered yellow title "C O U C H - L O B B Y". A rounded info box with three legible
German lines: "KARTE: HINTERHOF", "MODUS: RUNDEN", "SCHWIERIGKEIT: NORMAL". A small
amber info line "ⓘ Du hast MODUS auf RUNDEN gestellt". A compact status pill
"3 / 4 SPIELER · 2 BEREIT". Lower half marked as THUMB ZONE: label "MODUS" above a row
of three large 320x150 tap buttons "ENDLOS" / "RUNDEN" / "CHALLENGE" with "RUNDEN"
selected in solid yellow #FFD23F; label "SCHWIERIGKEIT" above a second row
"LEICHT" / "NORMAL" / "HART" with "NORMAL" selected in yellow. At the very bottom a
large green #3DDC84 button "● BEREIT ✓" (960x180) and tiny grey footnote
"START kommt vom BILDSCHIRM ⓘ". All German labels legible and correctly spelled.
NEGATIVE: world view, joystick, fire button, map thumbnail, four player cards, START
button on phone, gradients, 3D, blurry or gibberish text, landscape format.
```

**Warum die Prompts zusätzlich zu den Zahlen:** Das Bildmodell liefert Stil, Tonalität und Comic-Anmutung für die Abstimmung mit dem Team; die Tabellen 8.1–8.3 liefern die exakten Pixel für die spätere Godot-Umsetzung. Beides ist bewusst getrennt und widerspricht sich nicht (Zentrale: „Die Layout-Zahlen bleiben trotzdem drin").

---

## 9. Offene Risiken / Grenzfälle

| # | Risiko / Grenzfall | Auswirkung | Vorgabe / Mitigation (Design) | Status |
|---|--------------------|-----------|-------------------------------|--------|
| 9.1 | **5. Handy will beitreten** (alle 4 Slots belegt) | ENet-Connect würde hängen oder Slot 5 erzeugen | Host antwortet `session_full()` → Handy zeigt Vollbild `Diese Couch ist voll (4/4). Warte, bis ein Platz frei wird.` + Auto-Retry alle 3 s. **Kein** 5. Slot, kein Zuschauer-Modus (AA11). | ⚠ offen (Zuschauer-Modus bewusst ausgeschlossen) |
| 9.2 | **Konflikt-Gleichstand / Paketverlust** | Zwei `lobby_set` im selben 50-ms-Tick; `unreliable` Snapshot geht verloren | Host-Sequenz `rev` + Host-Uhr (4.4); Clients verwerfen `incoming.rev <= current.rev`; alle 500 ms ein **Full-State-Resync** zusätzlich zum Diff, damit ein verlorenes Snapshot nach ≤ 500 ms heilt. | ✅ spezifiziert |
| 9.3 | **Optimistic UI vs. Reject** | Tap wird angezeigt, dann `RUN_LOCKED` → kurz falscher Zustand | Rollback in 120 ms + Toast (4.2, 5.3). Akzeptiert: ≤ 120 ms „Flackern" ist besser als 50 ms Eingabeverzögerung. | ✅ akzeptiert |
| 9.4 | **Host bricht weg / Rollenwechsel während RUN** | 3 Handys ohne Bildschirm; Welt freeze | Auto-Reconnect 3 × 2 s (Idee 5); danach Overlay `Bildschirm nicht mehr erreichbar` + `ZURÜCK`. Rolle-Wechsel bleibt in RUN hart gesperrt (5.1, 5.3). | ⚠ Restrisiko: kein Host-Migration im Konzept (wäre Code-Änderung) |
| 9.5 | **Countdown-Abbruch** | Handy disconnectet oder BEREIT wird während `3…2…1` entzogen | Countdown pausiert bei `connected = false` eines belegten Slots → zurück zu `phase = LOBBY`, Toast `S2 ist weg — warten wir kurz.`. Kein Start mit halber Couch. | ✅ spezifiziert |
| 9.6 | **0 Handys verbunden** | START wäre "1 Spieler am Bildschirm" — ist das Couch? | **AA12 (gekennzeichnet):** Erlaubt (S1 allein bereit, START aktiv), aber Statuszeile `● Nur der Bildschirm spielt — Handys können jederzeit beitreten`. Kein Blockieren, sonst wirkt die Lobby kaputt. | ⚠ Produktentscheidung offen |
| 9.7 | **Handy wird quer gedreht** | 9:16-Layout passt nicht auf 1920×1080 | Rotation **gesperrt** (`portrait` Lock). Bei erzwungenem Landscape: zentrierter 1080 × 1920-Inhalt mit seitlichen `#0D0F14`-Balken + Hinweis `Bitte hochkant halten`. | ✅ spezifiziert |
| 9.8 | **Lange Namen / Emoji / Sonderzeichen** | Name 32 px sprengt 320 px Kartenbreite | Max **12 Zeichen**, Eingabe auf A–Z/0–9/Leerzeichen/Umlaute beschränkt, danach Ellipsis `…`; Handy-Kopf 420 px bei 32 px → ~13 Zeichen. Emoji abgelehnt mit Toast `Nur Buchstaben & Zahlen`. | ✅ spezifiziert |
| 9.9 | **TV-Overscan / 720p / 4K** | Panel bei 160/90 abgeschnitten oder zu klein | `stretch_mode = canvas_items`, `aspect = expand`; **Safe-Margin 5 %** zusätzlich (Panel effektiv 1520 × 855 auf Overscan-TVs). Typo-Skala skaliert linear, Mindestlesegröße 18 px @ 1080p → 24 px @ 720p-Äquivalent. Test auf 1280 × 720 und 3840 × 2160. | ⚠ Test offen |
| 9.10 | **Rot/Grün-Blindheit** | BEREIT nur per Farbe erkennbar | Bereit = **Farbe + Form + Text**: gefüllter Punkt `●` vs. hohler `○` + Label `BEREIT`/`WARTET…` + 3 px Ring in Slotfarbe (Idee 3). Nie Farbe allein. | ✅ spezifiziert |
| 9.11 | **4 Handys spielen denselben Blip gleichzeitig** | Sound-Brei / Echo | Fremder Blip nur auf **Bildschirm** + dem **auslösenden** Handy; alle anderen Handys bleiben stumm, sehen aber den 200 ms Flash. Lautstärke −6 dB, 60 ms. | ✅ spezifiziert |
| 9.12 | **Kartenwahl nur am Bildschirm (AA4)** | Spannung zu „JEDER darf umstellen" | Brief legt *einstellbar* nur Modus + Schwierigkeit fest; Karte ist laut A3 nur **sichtbar**. Bewusst so entschieden (AA4). Falls der Nutzer Kartenwahl doch je Gerät will: gleiche `lobby_set`-Mechanik, drittes Toggle-Set auf dem Handy (320 × 150 px) — würde Abschnitt 3 um 1 Zeile erweitern. | ⚠ bewusste Annahme, Änderung möglich |
| 9.13 | **Bildmodell rendert deutsche Umlaute falsch** | `SCHWIERIGKEIT`, `WARTET…`, `≈` im Mockup verstümmelt | Prompt 8.4 fordert korrekte Rechtschreibung explizit; generiertes PNG dient nur der **Stilabstimmung**, finale Labels werden in Godot als Text-Layer gesetzt, nicht aus dem Bild übernommen. | ⚠ bekannt, akzeptiert |
| 9.14 | **Lobby + HUD Input-Kollision** | Touch auf Lobby triggert Joystick/Feuerknopf | `phase = LOBBY` ⇒ Lobby-`CanvasLayer` hat exklusiven Input, HUD-Layer `mouse_filter = IGNORE`; harter Schnitt bei `RUN` (Idee 7). | ✅ spezifiziert |
| 9.15 | **„Letzte Änderung gewinnt" fühlt sich willkürlich an** | Spieler streiten, wer zuletzt gedrückt hat | 4-s-Hinweiszeile mit `last_actor` + 200 ms Flash + Blip (4.3, Idee 2) macht die Ursache **benennbar** statt unsichtbar. Kein Veto, kein „Gewinner" (Nutzer-Entscheid). | ✅ UX-Mitigation, soziales Restrisiko |

**AA11 / AA12 (gekennzeichnet):** Zuschauer-Modus und Solo-Start mit 0 Handys sind nicht vom Nutzer festgelegt; beide sind oben als begründete Annahmen mit ⚠ markiert und können ohne Strukturbruch umentschieden werden.

---

## Selbst-Checkliste A1–A7

| Anforderung | Erfüllt? | Wo (Abschnitt / Stelle) | Nachweis |
|-------------|----------|-------------------------|----------|
| **A1** Vor JEDER Runde schickes Lobby-Fenster, Run startet erst nach Start-Bestätigung | **JA** | §1 (Ist→Soll, Zeile 1–2), §2 (Panel 1600×900 + Wireframe), §5.3 (`phase → ENDE` → automatisch zurück in Lobby), §6 (Kachel öffnet Lobby, nie direkt das Spiel), §8.1 (30 renderbare Elemente), §7 Idee 7 (Countdown vor RUN) | START-Button 8.1.30, `phase`-Kreis LOBBY→COUNTDOWN→RUN→ENDE→LOBBY |
| **A2** Mitspieler sichtbar (Slot, Name, Farbe, bereit/frei) | **JA** | §2 (Spielerkarten-Tabelle + Wireframe S1–S4), §8.1.7–8.1.14 (Badge, Name, Hex, Bereit-Punkt), §8.3 (Zustände Frei/Bereit), §7 Idee 3 (Farbcode) | 4 Karten 352×210, Slot-Badge `S1..S4`, `● BEREIT` / `○ WARTET…` / `FREI` |
| **A3** Karte + Schwierigkeit + Modus sichtbar | **JA** | §2 (Karten-Vorschau + MODUS-/SCHWIERIGKEIT-Toggles), §3 (Info-Block auf dem Handy: alle drei als Text), §8.1.18–8.1.26, §8.2.6, §8.4-Prompt (map preview + beide Toggle-Reihen) | `HINTERHOF`, `RUNDEN`, `NORMAL` auf Bildschirm UND Handy |
| **A4** JEDES Gerät kann Spielmodus UND Schwierigkeit einstellen | **JA** | §3 (MODUS/SCHWIERIGKEIT Toggle-Zeilen auf jedem Handy), §4.2 (`lobby_set` von S2–S4 + Host), §5.2 (explizit), §8.2.11 / 8.2.13 (320×150 Tap-Ziele), §8.4/8.5-Prompts | „jeder darf umstellen" in §2-Label + §8.1.16; kein Host-Veto (§4.4) |
| **A5** Modus-Wechsel-Konzept (Rolle Bildschirm↔Spieler + Spielmodus) | **JA** | §5.1 (Rollen-Wechsel, `couch_role.cfg`, Bestätigungsdialog, `session_close`), §5.2 (Spielmodus), §5.3 (Sperre/Hinweis bei RUN), §5.4 (3 Wege, Couch-Modus verlassen) | Zwei-Wechsel-Tabelle am Anfang von §5 + `lobby_reject("RUN_LOCKED")` |
| **A6** Startkachel umbenennen (statt „LAN SPIEL") | **JA** | §6 komplett: **`COUCH SPIELEN`** + Unterzeile `1 Bildschirm · bis zu 4 Handys` + Icon (SVG-Motiv, 96×96) + Begründung + Kachel-Spec 480×200 @ x=720,y=430 | Kandidaten-Vergleich inkl. Prüfung der Brief-Beispiele |
| **A7** Ist→Soll + kreative UX-Ideen | **JA** | §1 (9-zeilige Ist→Soll-Tabelle), §7 (7 Ideen: Animation, Sound, Farbcode, Onboarding, Fehler-/Leerzustände, Bereit-Feedback, Countdown — je mit Zahlen + Begründung) | Micro-Idee Modus-Badge zusätzlich; alle 6 im Brief genannten Themen abgedeckt |

**Zusatz-Check (Zentrale / Brief):** 9 Abschnitte vollständig ✓ · Layout-Spec mit echten Zahlen (§8.0–8.3) ✓ · EN-Text-zu-Bild-Prompt Bildschirm (§8.4) ✓ · EN-Prompt Handy (§8.5) ✓ · Zustände Standard/Hover/Gewählt/Bereit/Gesperrt (§8.3) ✓ · Deutsch ✓ · nur `KONZEPT_B_HUNYUAN.md` geschrieben ✓ · keine anderen Projektdateien geändert ✓ · Annahmen AA1–AA12 gekennzeichnet ✓.

**Datei:** `C:/Users/vince/Games/comic-shooter/KONZEPT_B_HUNYUAN.md` · Konzept B (Hunyuan) · unabhängig erstellt ohne Einsicht in Konzept A.

