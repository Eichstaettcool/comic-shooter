# model-map.md — Power-Modelle je Game-Studio-Bereich (BUDGET-DECKEL)
Nur Cloud: **Alibaba Token Plan** + **Ollama Cloud**. Keine lokalen Modelle.
Quellen (Kataloge, 2026): qwencloud.com/models, alibabacloud Model Studio, ollama.com/search?c=cloud.

## BUDGET-REGEL (verbindlich)
- **Höchstes Tier („max") = NUR `qwen4` (Alibaba) oder `hy4` (Ollama).**
- **NICHT nutzen (zu teuer):** Qwen3.8-Max, Qwen3.7-Max, DeepSeek-V4-Pro.
- Standard bleibt günstig: DeepSeek-V4.1-Flash, Qwen3.8/3.7-Flash, Qwen3-VL-Plus, Qwen-Image, Wan.
- Teure Nicht-Max-Modelle (kimi-k3.1-pro, glm-5.3) nur auf ausdrückliche Freigabe.

## Katalog (verfügbar)
**Alibaba:** **qwen4** (Top-Tier, budget-ok), Qwen3.8-Flash, Qwen3.7-Plus (GUI), Qwen3-VL-Plus,
DeepSeek-V4.1-Flash (Coding/Agent), Qwen-Image-3.0, Qwen-Image-2.1, Wan3.0 (30 s),
Wan2.7-T2V/I2V/VideoEdit.  — *Qwen3.8-Max / Qwen3.7-Max / DeepSeek-V4-Pro: zu teuer, meiden.*
**Ollama Cloud:** **hy4** (770B, Bild+Video, Top-Tier budget-ok), glm-5.3(+flash), kimi-k2.7-code,
deepseek-v4.1-flash, minimax-m3.1-flash, nemotron-3-ultra, mistral-large-4, clef (27B Decision).

## 1) Entscheider "Jeff" / Architektur / Design  (Agenten: decider, architect, general)
| Zweck | Alibaba | Ollama Cloud |
|---|---|---|
| Harte Richtungsentscheidung | **qwen4** | **hy4** |
| Architektur / Root-Cause | qwen4 | hy4 |
| Recherche / Konzept | qwen4 / DeepSeek-V4.1-Flash | hy4 |
Unsere Route: `deep` (qwen4), `general` (hy4). Genau der gedeckelte Top-Tier.

## 2) Netcode / Code  (Agent: netcode, Route `code`)
| Zweck | Alibaba | Ollama Cloud |
|---|---|---|
| Harte Bugs/Umbauten | **qwen4** | **hy4** |
| Agentic Coding (große Repos) | DeepSeek-V4.1-Flash | kimi-k2.7-code |
| Masse / schnelle Edits | DeepSeek-V4.1-Flash | deepseek-v4.1-flash |
Unsere Route: `code` (DeepSeek-V4.1-Flash). Für Knacknüsse `qwen4`/`hy4` — kein Max-Ultra.

## 3) UI (HUD/Overlays)  — KOMBI  (Agent: ui, Route `ui`)
| Schritt | Modell |
|---|---|
| Screenshot/Controls verstehen | Qwen3-VL-Plus (Alibaba) / glm-5.3-flash (Ollama) |
| GUI-Automation/Screen-Reading | qwen3.7-plus |
| Icons/Panels/Mockups erzeugen | **Qwen-Image-3.0** (Power) / Qwen-Image-2.1 (Masse) |
| Godot Control-Nodes schreiben | DeepSeek-V4.1-Flash |
| Abnahme (Screenshot vs. Prüfliste) | Qwen3-VL-Plus |

## 4) UX (Flows/Layout/Schema)  — KOMBI  (Agent: ux, Route `ux`)
| Zweck | Modell |
|---|---|
| Flows/Hierarchy bewerten | **qwen4** / hy4 |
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
| 3D | 3D-API (Fal/Replicate) — kein teures Max-Textmodell nötig |

## 6) Audio  — (Agent: audio)
Auf beiden Anbietern schwach vertreten → **Hosted-API** (kein lokal):
| Zweck | Empfehlung |
|---|---|
| Musik | Suno / Udio (API) oder ACE-Step über Replicate/Fal |
| SFX | ElevenLabs SFX / Stable Audio (API) |
| Voice/TTS/Ansager | qwen3-omni / qwen-audio (Alibaba) oder ElevenLabs |

## 7) Visual-Prüfung / QA  (Agenten: visual, qa, Routen `visual`/`fast`)
| Zweck | Modell |
|---|---|
| Screenshots gegen Prüfliste | Qwen3-VL-Plus (Alibaba) / glm-5.3-flash, hy4 (Ollama) |
| Belege/Logs zusammenfassen | DeepSeek-V4.1-Flash (Route `fast`) |

## 8) Video / Cinematics
Alibaba: Wan3.0-video-prime (30 s) · Wan2.7-T2V/I2V/VideoEdit. Ollama: keine Video-Gen.

---

## Empfehlung für UNSER Projekt (Power, budget-gedeckelt)
- **Jeff/Architektur:** **qwen4** (Alibaba) oder **hy4** (Ollama). Kein Qwen3.x-Max/DeepSeek-V4-Pro.
- **Code/Netcode:** DeepSeek-V4.1-Flash als Brot; für Härtefälle qwen4/hy4.
- **UI/UX-Kombi:** Qwen3-VL-Plus (sehen) + Qwen-Image-3.0 (Mockups) + DeepSeek-V4.1-Flash (Godot-UI).
- **Art:** Qwen-Image-3.0 (Sprites) + Wan2.7-I2V (Anim); Cinematic später Wan3.0.
- **Audio:** extern (Suno/Replicate/ElevenLabs) — die zwei Abos decken es nicht.
- **QA/Visual:** Qwen3-VL-Plus / glm-5.3-flash.

## Mapping auf Hermes-Routen
`deep` = **qwen4** ✓ (gedeckelt) · `code` = DeepSeek-V4.1-Flash ✓ (Härtefall → qwen4/hy4) ·
`general` = hy4 ✓ · `ui/ux` = DeepSeek-V4.1-Flash + Qwen3-VL-Plus · `visual` = Qwen3-VL-Plus/glm-5.3-flash ·
`audio` = extern · `fast` = DeepSeek-V4.1-Flash ✓.