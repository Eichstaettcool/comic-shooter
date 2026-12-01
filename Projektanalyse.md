# Comic Shooter – Projektanalyse und Mehrspieler-Diagnose

Stand 1. Dezember 2026 · Getestet mit Godot 4.7.2 unter Windows

**Der Mehrspieler-Kern funktioniert im lokalen Zweiprozess-Test.** Die wichtigsten Fehler im Code betreffen die WLAN-Suche, die Rückmeldung bei einem fehlgeschlagenen Verbindungsaufbau und den zweiten Verbindungsversuch nach dem Verlassen einer Lobby.

## Was tatsächlich getestet wurde

Für den Test liefen zwei getrennte Godot-Prozesse mit eigenen Testprofilen auf demselben PC. Der Host lauschte auf allen Adaptern. Der Client verband sich direkt mit `127.0.0.1` auf dem Testport `17826`. Er erhielt Sitz 2 und nach dem Anlauf 20 Zustandsupdates pro Sekunde. Der Host startete die Runde, und auf dem Client kam die Waffe `PISTOLE` an. Ein erster Versuch innerhalb der Netzwerksandbox hatte nach 70 Sekunden keine Verbindung hergestellt. Der erfolgreiche Lauf außerhalb der Sandbox verwendete denselben Spielcode. [Verwendeter Diagnosetest](project/scripts/tools/diag/diag_waffe187.gd)

Zusätzlich wurden alle 179 GDScript-Dateien mit der installierten Engine auf Ladefähigkeit geprüft. Die Analyse lief in Projektkopien. Die Spieldateien und vorhandenen Spielprofile blieben unangetastet. Der Test deckt weder die automatische WLAN-Suche zwischen zwei Geräten noch den Android-Export, den Router oder einen Internetbeitritt ab. Die genaue Ursache auf dem betroffenen Gerät bleibt offen.

## Fehler im Mehrspieler-Modus

### 1. Hohe Priorität – Die Lobby öffnet sich trotz Startfehler

Der Transport meldet einen Fehler, wenn der Host seinen Port nicht binden kann. Der GameManager hat den Mehrspieler-Modus zu diesem Zeitpunkt bereits aktiviert und öffnet anschließend die Lobby. Auch der Client wechselt in die Lobby, bevor ihm der Host einen Sitz bestätigt hat. Ein leeres IP-Feld führt zu einem Verbindungsversuch mit dem eigenen Gerät. Für den Spieler sehen deshalb ein erfolgreich gestarteter Host und ein belegter Port gleich aus.

**Reparatur:** Leere Eingaben direkt im Menü melden. Den Host erst nach erfolgreicher Portbindung als aktiv anzeigen. Auf dem Client bis zur Sitzvergabe „Verbinde …“ anzeigen. Bei Fehler oder Zeitüberschreitung den Versuch aufräumen und die Eingabe wieder freigeben. [Start des Netzwerkkerns](project/scripts/core/gm/gm_mp_events.gd) · [Host- und Client-Lobby](project/scripts/core/gm/gm_mp_sync.gd)

### 2. Hohe Priorität – Nach „Zurück“ bleibt die alte Sitzung erhalten

`leave_lobby()` ruft die Aufräumroutine des älteren Netzwerksystems auf. Diese stoppt den aktuellen ENet-Kern nicht und lässt `mp_ref` gesetzt. Beim nächsten Verbindungsversuch sieht `_mp_starten()` die vorhandene Referenz und kehrt sofort zurück. Das erklärt, warum nach einem Fehlversuch ein kompletter Spielneustart helfen kann.

**Reparatur:** Beim Verlassen den Transport stoppen, die Signalverbindungen der Lobby lösen und Referenz, Rolle und Modus zurücksetzen. Der entscheidende Regressionstest ist „Host A beitreten → zurück ins Menü → Host B beitreten“, alles im selben Prozess. [Lobby verlassen](project/scripts/core/gm/gm_mp_sync.gd) · [NetManager.leave](project/scripts/net/net_manager.gd) · [Startbedingung](project/scripts/core/gm/gm_mp_events.gd)

### 3. Hohe Priorität – Zwei Suchroutinen beanspruchen UDP-Port 7778

Beim ersten Öffnen des LAN-Menüs startet das Spiel die neue und die alte Hostsuche. Beide versuchen, UDP-Port `7778` zu belegen. Beim Verlassen schaltet `leave()` die Verarbeitung eingehender Anzeigen ab. Beim erneuten Öffnen kann `disco_start()` wegen des noch vorhandenen Sockets vorzeitig zurückkehren, während die Verarbeitung deaktiviert bleibt.

**Reparatur:** Pro Netzwerkmodus genau einen Empfänger betreiben. Beim Öffnen des Menüs das Abfragen eingehender Pakete aktivieren. Auf einem zweiten Gerät prüfen, ob der Host sowohl beim ersten Öffnen als auch nach Schließen und Wiederöffnen erscheint. [LAN-Menü](project/scripts/ui/panels/lan_panel.gd) · [UDP-Empfänger und Verarbeitung](project/scripts/net/net_manager.gd)

### 4. Hohe Priorität bei mehreren Adaptern – Der Host kann auf der falschen IP lauschen

Der Host bewertet lokale IP-Bereiche und Adapternamen und bindet den Spielport an die ausgewählte Adresse. Bei WLAN, VPN, Hotspot oder virtuellen Adaptern kann eine gültige Adresse gewinnen, die das Handy nicht erreicht. Die Hostanzeige leitet außerdem eine Broadcast-Adresse der Form `a.b.c.255` ab. Ob das die richtige Adresse ist, hängt von der Subnetzmaske ab. Beim Antippen eines gefundenen Hosts reicht die Liste nur die IP weiter, obwohl die Anzeige auch den Spielport enthält.

**Reparatur:** Den LAN-Host auf allen geeigneten Adaptern lauschen lassen oder eine Adapterauswahl anbieten. Die Broadcast-Adresse je Schnittstelle korrekt bestimmen. Für den Beitritt die erreichbare Absenderadresse und den angekündigten Spielport übernehmen. [Adapterwahl](project/scripts/net/net_manager.gd) · [Bindung des Spielports](project/scripts/net/mp/mp_net.gd) · [Hostanzeige](project/scripts/net/mp/mp_annzeige.gd) · [Beitritt aus der Liste](project/scripts/ui/panels/lan_panel.gd)

### 5. Mittlere Priorität – Das Handy kann vor dem Host ins Spiel wechseln

Der Host versendet schon in der Lobby Zustandsupdates. Der Client kann sich beim ersten Update auf `PLAYING` setzen und das Spiel-HUD einblenden, bevor der Host den Countdown beendet oder überhaupt Start gedrückt hat.

**Reparatur:** Den Wechsel ins Spiel an die bereits vorhandene, vom Host bestätigte Phase `RUN` koppeln. Ein später beitretender Client muss die aktuelle Phase ebenfalls erhalten. Zum Prüfen ein Handy verbinden, den Host zunächst in der Lobby lassen und erst danach den Countdown starten. [Verarbeitung des ersten Updates](project/scripts/core/gm/gm_mp_events.gd) · [Lobbyphasen](project/scripts/core/gm/gm_lobby.gd)

## So lässt sich das Problem auf PC und Handy eingrenzen

1. Beide Geräte mit demselben lokalen Netz verbinden und das Spiel auf beiden frisch starten.
2. Auf dem PC **Bildschirm** wählen. Auf dem Handy **Spieler → LAN Spiel** öffnen und die tatsächliche WLAN-IPv4 des PCs direkt eingeben. Der Standard-Spielport ist **UDP 7777**. Die automatische Suche nutzt **UDP 7778**.
3. Funktioniert der direkte Beitritt bei leerer Hostliste, zuerst die Suche auf Port 7778 untersuchen. Scheitert auch der direkte Beitritt, im Hostprotokoll nach `[TRANSPORT][SRV]` suchen. Stimmen Bind-Adresse und Port mit dem beabsichtigten Netzwerk überein? Zeigt der Eintrag `err=0`? Danach die Freigabe des Spiels in der Windows-Firewall für das private Netzwerk prüfen. Die Android-Internetberechtigung ist im Export-Preset bereits eingeschaltet. [Android-Preset](project/export_presets.cfg)
4. Meldet der Client `welcome slot=…`, hat der Host bereits einen Sitz vergeben. Ab hier helfen die Zustandsupdates und der Wechsel der Lobbyphase bei der Eingrenzung.
5. Den Versuch anschließend nach „Zurück“ wiederholen. Funktioniert nur der erste Beitritt, gezielt das Aufräumen der Sitzung und die Reaktivierung der Suche prüfen.

## Was für gemeinsames Spielen über das Internet fehlt

Der aktuelle Modus ist als Couch-Koop aufgebaut. Der Host zeigt die Spielwelt. Das Handy blendet seine Welt aus und dient als Controller mit HUD. Die Hostsuche erreicht Geräte im lokalen Netz. Für einen direkten Beitritt aus einem anderen Haushalt muss der Host über das Internet per UDP erreichbar sein. Bei einem üblichen Heimanschluss mit unterstützter Portweiterleitung betrifft das den Spielport 7777. [Controller-Modus](project/scripts/core/gm/gm_mp_events.gd) · [Godot-Dokumentation zum Internet-Hosting](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html#hosting-considerations)

Für ein Angebot mit Raumcode ohne manuelle Routerkonfiguration braucht das Projekt eine erreichbare Vermittlung und einen Verbindungsweg, etwa über einen öffentlichen Spielserver oder ein Relay. Sollen beide Spieler an ihrem eigenen Bildschirm spielen, braucht der Client zusätzlich eine eigene Weltansicht. Ein öffentlich erreichbarer Host allein ändert den Controller-Modus nicht.

## Weitere Befunde im Projekt

| Bereich | Befund | Empfohlene Änderung |
|---|---|---|
| Drei fehlerhafte Skripte | Von 179 geprüften GDScript-Dateien ließen sich drei nicht laden. `gm_new.gd` verwendet `margin=5` in einem Funktionsaufruf. `pc_new.gd` verwendet ungültige Tastenkonstanten wie `Key.W`. Bei `check_chain.gd` wird die Typableitung aus `JSON.parse_string()` als Fehler behandelt. Die aktive Hauptszene startet. | Beim Prüfwerkzeug den JSON-Rückgabewert explizit typisieren. Für die beiden alternativen Controller klären, ob sie noch benötigt werden. [GameManager-Entwurf](project/scripts/gm_new.gd) · [Spieler-Entwurf](project/scripts/pc_new.gd) · [Prüfung der Vererbungskette](project/scripts/tools/check_chain.gd) |
| Spielstand | Das Profil wird direkt in die bestehende Datei geschrieben. Beim Laden wird der Typ zunächst geprüft, später aber außerhalb der Prüfung erneut `d.get(...)` aufgerufen. Ein unterbrochener Schreibvorgang kann dadurch Fortschritt kosten und das nächste Laden stören. | Zunächst in eine temporäre Datei schreiben und eine letzte gültige Sicherung behalten. Bei ungültigem Dateiinhalt vor sämtlichen Dictionary-Zugriffen abbrechen oder die Sicherung laden. [Profilverwaltung](project/scripts/core/profile.gd) |
| Ladezeit beim Beitritt | Allein der Texturschritt `boss-designs` dauerte im Test auf beiden Prozessen rund **5,1 Sekunden**. Der Client lädt diese Texturen noch vor dem Verbindungsaufbau, obwohl er anschließend seine Welt ausblendet. Für den Spieler kann das wie ein ignorierter Beitreten-Klick aussehen. | Beim Beitritt zunächst nur Lobby-, HUD- und Controller-Grafiken erzeugen. Das Laden der Host-Grafiken separat messen. [Beitritt](project/scripts/core/gm/gm_mp_sync.gd) · [Texturaufbau](project/scripts/autoload/texture_manager.gd) |
| Rundenbalance | Die Lobby übersetzt `hardcore` in `hart`, der Rundenkatalog übersetzt `hart` in `schwer`. Dadurch verwenden „Hardcore“ und „Schwer“ bei bestimmten Werten dieselbe Balance, etwa bei der HP-Kurve. | Für jede sichtbare Schwierigkeitsstufe eine eindeutige Zuordnung vorsehen und die vier Stufen anhand derselben Runde vergleichen. [Lobby-Zuordnung](project/scripts/core/gm/gm_lobby.gd) · [Rundenbalance](project/scripts/core/rounds.gd) |
| Online-Bestenliste | Beide frischen Testprofile meldeten `[LB][CFG] backend=lokal url=- quelle=keine`. In der Projektkonfiguration steht `ntfy`, die Backend-Auswahl verwirft diesen Wert, und eine Standard-Server-URL fehlt. | Für eine gemeinsame Bestenliste den gewünschten Dienst konfigurieren und mit zwei Profilen das Einreichen und Abrufen prüfen. Das ist unabhängig von der ENet-Verbindung. [Projektkonfiguration](project/project.godot) · [Backend-Auswahl](project/scripts/net/leaderboard.gd) |
| Buildversionen | README, GameManager, Windows-Export und Android-Export nennen jeweils andere Versionen: `1.60`, `1.88`, `1.92` und `1.95`. Bei einem Gerätefehler ist schwer erkennbar, welche Builds zusammenspielen. | Eine gemeinsame Buildkennung erzeugen und im Menü, in den Exporten und im Verbindungsprotokoll ausgeben. [README](README.md) · [GameManager-Version](project/scripts/core/gm/gm_state.gd) · [Export-Presets](project/export_presets.cfg) |

## Empfohlene Reparaturreihenfolge

1. Startfehler sichtbar machen, den Handshake bestätigen und abgebrochene Sitzungen vollständig aufräumen.
2. Die WLAN-Suche auf einen Empfänger reduzieren und den Beitritt über den tatsächlich gefundenen Endpunkt führen.
3. Auf Windows und Android direkten Beitritt, Beitritt aus der Hostliste, Lobby-Countdown und erneuten Beitritt nach Abbruch testen.
4. Das Profil gegen unterbrochene Schreibvorgänge absichern. Anschließend die fehlerhaften Skripte, den Ladehänger, die Schwierigkeitszuordnung und die Buildkennungen bereinigen.
5. Falls Fern-Koop zum Spielziel gehört, zunächst festlegen, was jeder Spieler auf seinem Gerät sehen soll. Daraus ergeben sich die Anforderungen an die Client-Ansicht und an das Hosting.
