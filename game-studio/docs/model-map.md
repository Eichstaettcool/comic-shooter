# model-map.md — Power-Modelle je Game-Studio-Bereich
Nur Cloud: **Alibaba Token Plan (Model Studio)** + **Ollama Cloud**. Keine lokalen Modelle.
Quellen (Kataloge, 2026): qwencloud.com/models, alibabacloud Model Studio, ollama.com/search?c=cloud.

## Katalog (verfügbar)
**Alibaba:** Qwen4-Max (2.4T, flagship), Qwen3.8-Max (2.4T, long-horizon Coding), Qwen3.7-Max,
DeepSeek-V4-Pro (Reasoning), DeepSeek-V4.1-Flash (Coding/Agent, schnell), Qwen3.8-Flash,
Qwen3.7-Plus (GUI/Screen-Reading), Qwen3-VL-Plus (Vision+Coding), Qwen-Image-3.0, Qwen-Image-2.1,
Wan3.0-video-prime (30 s), Wan2.7-T2V/I2V/VideoEdit.
**Ollama Cloud:** kimi-k3.1-pro (3T, multimodal), glm-5.3 (bestes offenes Coding) + glm-5.3-flash
(18B aktiv, multimodal), kimi-k2.7-code, hy4 (770B, Bild+Video), deepseek-v4.1-flash,
minimax-m3.1-flash (Computer-Use), nemotron-3-ultra, mistral-large-4 (1.05T), inkling-2-small,
**clef** (Cloudflare 27B, „state→decision"-Modell).

## 1) Entscheider "Jeff" / Architektur / Design  (Agenten: decider, architect, general)
| Zweck | Alibaba (max Power) | Ollama Cloud |
|---|---|---|
| Harte Richtungsentscheidung | Qwen4-Max | kimi-k3.1-pro |
| Architektur / Root-Cause | Qwen3.8-Max | glm-5.3 / hy4 |
| Recherche / Konzept | Qwen3.7-Max | hy4 (770B, Bild+Video) |
Unsere Route: `deep` (Qwen4-Max), `general` (hy4).
Hinweis: `clef` (27B) ist ein echtes Decision-Modell — nett für billige, strukturierte
Ja/Nein-Entscheidungen, aber zu klein als „Jeff" bei Power-Anspruch.

## 2) Netcode / Code  (Agent: netcode, Route `code`)
| Zweck | Alibaba | Ollama Cloud |
|---|---|---|
| Härteste Bugs/Umbauten | DeepSeek-V4-Pro / Qwen3.8-Max | glm-5.3 |
| Agentic Coding (große Repos) | DeepSeek-V4.1-Flash | kimi-k2.7-code |
| Masse / schnelle Edits | DeepSeek-V4.1-Flash | deepseek-v4.1-flash |
Unsere Route: `code` (DeepSeek-V4.1-Flash). Power-Upgrade für Knacknüsse: glm-5.3 (Ollama).

## 3) UI (HUD/Overlays)  — KOMBI  (Agent: ui, Route `ui`)
Pipeline: **Sehen → Erzeugen → Code → Prüfen**
| Schritt | Modell |
|---|---|
| Screenshot/Controls verstehen | Qwen3-VL-Plus (Alibaba) / glm-5.3-flash (Ollama) |
| GUI-Automation/Screen-Reading | qwen3.7-plus |
| Icons/Panels/Mockups erzeugen | **Qwen-Image-3.0** (Power) / Qwen-Image-2.1 (Masse) |
| Godot Control-Nodes schreiben | DeepSeek-V4.1-Flash / glm-5.3 |
| Abnahme (Screenshot vs. Prüfliste) | Qwen3-VL-Plus |

## 4) UX (Flows/Layout/Schema)  — KOMBI  (Agent: ux, Route `ux`)
| Zweck | Modell |
|---|---|
| Flows/Hierarchy bewerten | Qwen3.8-Max / glm-5.3 |
| Screen-Mockups | Qwen-Image-3.0 |
| Screens interpretieren | Qwen3-VL-Plus / qwen3.7-plus |
Messwerte (Positionen/Abstände) in Tabelle — kein „sieht gut aus".

## 5) Art / Sprites  — KOMBI  (Agent: art)
| Schritt | Modell |
|---|---|
| Basis-Sprite (Comic/Pixel-Look) | Qwen-Image-3.0 |
| Viele Varianten (Masse) | Qwen-Image-2.1 (7B, billig) |
| Animation (kurz) | Wan2.7-I2V (2–15 s, mit Audio) |
| Cinematic/Trailer | Wan3.0-video-prime (30 s) |
| 3D | kimi-k3.1-pro (3D-Creation) oder 3D-API (Fal/Replicate) |

## 6) Audio  — (Agent: audio)
Auf beiden Anbietern schwach vertreten → **Hosted-API** nötig (kein lokal):
| Zweck | Empfehlung |
|---|---|
| Musik | Suno / Udio (API) oder ACE-Step über Replicate/Fal |
| SFX | ElevenLabs SFX / Stable Audio (API) |
| Voice/TTS/Ansager | qwen3-omni / qwen-audio (Alibaba) oder ElevenLabs |
Hinweis: Text→Audio ist der einzige Bereich, wo die zwei Abos nicht reichen.

## 7) Visual-Prüfung / QA  (Agenten: visual, qa, Routen `visual`/`fast`)
| Zweck | Modell |
|---|---|
| Screenshots gegen Prüfliste | Qwen3-VL-Plus (Alibaba) / glm-5.3-flash, hy4 (Ollama) |
| Belege/Logs zusammenfassen | DeepSeek-V4.1-Flash (Route `fast`) |

## 8) Video / Cinematics
Alibaba: Wan3.0-video-prime (30 s, Referenz/Edit) · Wan2.7-T2V/I2V/VideoEdit.
Ollama: keine Video-Gen (nur Verständnis via hy4/kimi).

---

## Empfehlung für UNSER Projekt (Power, Cloud)
- **Code/Netcode:** DeepSeek-V4.1-Flash als Brot, **glm-5.3** für die harten Bugs.
- **Jeff/Architektur:** **Qwen4-Max** (Alibaba) — stärkste Entscheidungs-Power.
- **UI/UX-Kombi:** Qwen3-VL-Plus (sehen) + **Qwen-Image-3.0** (Mockups) + DeepSeek-V4.1-Flash (Godot-UI).
- **Art:** Qwen-Image-3.0 (Sprites) + Wan2.7-I2V (Anim) — Cinematic später Wan3.0.
- **Audio:** extern (Suno/Replicate/ElevenLabs) — die zwei Abos decken es nicht.
- **QA/Visual:** Qwen3-VL-Plus / glm-5.3-flash.

## Mapping auf Hermes-Routen (aktuell → empfohlen)
`deep` Qwen4-Max ✓ · `code` DeepSeek-V4.1-Flash ✓ (Upgrade glm-5.3) · `general` hy4 ✓ ·
`ui/ux` → DeepSeek-V4.1-Flash + Qwen3-VL-Plus · `visual` → Qwen3-VL-Plus/glm-5.3-flash ·
`audio` → extern (Suno/ElevenLabs) · `fast` DeepSeek-V4.1-Flash ✓.