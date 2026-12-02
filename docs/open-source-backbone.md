# Open-Source Building Blocks for Talevox
*Research Dec 2, 2026. Licenses summarized from repo pages and model cards as of this date. Re-check the LICENSE file before copying any code or weights. Not legal advice.*

---

## 1. Bottom line
- **No open-source project is a ready-made backbone for our product.** Every full-cast project found is a *single-user local tool* (desktop / Gradio / Pinokio). None has multi-tenant accounts, job queues, credits, IAP, ads, or a community.
- **The audio pipeline is where open source saves real time.** The best projects already solve EPUB parsing, LLM speaker/emotion annotation, per-line rendering, voice cloning/design, and M4B packaging. Borrowing them could save **~1–2 months** on the pipeline prototype (Phase 1).
- **The app shell has good starters:** Expo + Supabase + RevenueCat templates cover auth, database, and in-app purchases. RevenueCat's open-source SDK also does web billing, so there's one wallet across iOS, Android, and web.
- **The open TTS/music models make a cheaper "Standard" tier possible later.** Self-host Qwen3-TTS + ACE-Step on rented GPUs instead of paying per character. Launch on APIs first, then move the free tier to self-hosted models once volume justifies GPUs.

### License rule of thumb (for a closed-source commercial app)
| License | Can we build on it? |
|---|---|
| MIT / Apache-2.0 | ✅ Yes, keep attribution notices |
| GPL-3.0 | ⚠️ Server-side only. Never ship GPL code inside the mobile/desktop app. Best used as reference reading |
| AGPL-3.0 | ❌ Avoid copying. Network use triggers source-sharing |
| Non-commercial / research / CC-BY-NC | ❌ Reference only, never in production |
| FSL / source-available | ❌ Can't be used for a competing product, reference only |
| Stability Community License | ⚠️ Free commercial use under $1M annual revenue, then an enterprise license |

---

## 2. Full-cast audiobook pipelines (the core)

| Project | License | What it gives us | Verdict |
|---|---|---|---|
| **Alexandria** (`Finrandojin/alexandria-audiobook`) | **MIT** | LLM script annotation (speaker + per-line style directions), **second LLM review pass** that fixes misattribution, auto persona → voice design → clone per character, Qwen3-TTS built in, LoRA voices, non-verbal sounds, per-speaker multitrack export (Audacity), chaptered M4B. Works with any OpenAI-compatible LLM. | ⭐ **Best match.** Study its annotation prompts, script schema, and review pass. Port the logic into our worker service. |
| **BookForge Studio** (`kenning/bookforge-studio`) | **MIT** | Model-agnostic: multiple TTS engines (Dia, Higgs, etc.), single- and multi-speaker, optional local speaker identification via Ollama, local or hosted. | ⭐ Reference for the **TTS provider-adapter** design. |
| **ebook2audiobook** (`DrewThomasson/ebook2audiobook`) | **Apache-2.0**, ~18k stars | Mature EPUB/ebook ingestion, chapter detection, metadata, M4B packaging, voice cloning, 1,100+ languages, BookNLP character analysis, inline `[voice:…]` tags. | ⭐ Borrow **ingestion + chapterization + M4B/metadata** code. |
| **audiobook-creator** (`prakharsr/audiobook-creator`) | GPL-3.0 | Two-pass LLM character identification, gender/age scoring, LLM-inserted emotion tags (laugh/sigh/gasp) for Orpheus, Kokoro voices. | Read the approach, don't copy code (GPL). |
| **VoxNovel** (`DrewThomasson/VoxNovel`) | check | BookNLP quote attribution → per-character Coqui voices. | Older approach; reference only. |
| **Castwright** | FSL (source-available) | Series-consistent casting, Analyse → Cast → Manuscript → Generate flow. | UX inspiration only, no code. |
| **Audiobooker**, **chatterbox-audiobook**, **Audiobook Studio**, **Folivox**, **epub2tts**, **epub_to_audiobook**, **audiblez / autiobooks** | various | Simpler single- or multi-voice converters. Useful bits: loudness presets (chatterbox-audiobook), Gemini-TTS workflow (Folivox), Kokoro voice handling. | Cherry-pick ideas. |
| **ai-audio-books** (HF Space `ales/ai-audio-books`) | not stated | One of the few projects with an LLM **sound-effects design chain** placed on a timeline. | Read for the SFX placement idea. Ask the author before reusing code. |

**Closed products worth studying for design (not code):**
- AudioProducer.ai published engineering write-ups of its "Auto-Assign Characters" and "Auto-Assign Sounds" passes.
  - It builds a line-level speaker map, keeps voice choice on the *character record*, and places music beds, ambiences, and one-shot SFX from a library.
  - This is close to our planned design and confirms the approach.

### Speaker attribution research
- **BookNLP** (`booknlp/booknlp`): NER, coreference, and quote → speaker attribution for novels. A cheap deterministic pre-pass and a baseline for our eval set. Check its license file before bundling.
- Academic findings: explicit quotes are easy, implicit/anaphoric quotes are hard, and LLMs with whole-book character context beat older pipelines.
  - `deezer/llms_quotation_attribution` and the PDNC dataset (`Priya22/pdnc-lrec2022`) give labeled public-domain novels. These are ready-made **evaluation data** for our attribution accuracy.

---

## 3. Voice models (self-hostable)

| Model | License | Cloning | Notes | Use? |
|---|---|---|---|---|
| **Qwen3-TTS** | Apache-2.0 | ✅ ~3 s | Voice design + presets, streaming, maintained | ⭐ **Primary self-host candidate** |
| **Kokoro-82M** | Apache-2.0 | ❌ | Very cheap and fast, runs on CPU, but no updates since Aug 2025 | Budget narrator / instant preview |
| **Dia** (Nari Labs) | Apache-2.0 (+ forbidden uses) | ✅ | Dialogue-native, non-verbals (laughs), but stale since Nov 2025 | Experiment |
| **Chatterbox** (Resemble) | MIT | ✅ | Emotion "exaggeration" control, but **retired, unmaintained since Aug 2026** | Avoid for new builds |
| **MOSS-TTS** | Apache-2.0 | ✅ | Maintained | Evaluate |
| **IndexTTS-2** | Custom | ✅ | Strong emotion control. Free below 100M MAU / ¥1B revenue | Evaluate; lawyer check |
| **Orpheus** | Apache-2.0 + Llama 3.2 terms | ✅ | Emotion tags | Possible; extra license layer |
| F5-TTS | weights CC-BY-NC | ✅ | Non-commercial | ❌ |
| XTTS-v2 (Coqui) | Coqui Public Model License | ✅ | Non-commercial | ❌ |
| Fish Audio S2, Higgs Audio, Voxtral TTS, Breeze TTS 2 | research / NC | ✅ | Top quality, but not licensed for products | ❌ (unless commercial license bought) |
| VibeVoice (Microsoft) | MIT, "research use only" | — | Long-form code removed | ❌ |

**Plan:**
- Launch on APIs: Gemini TTS for Standard, ElevenLabs for Premium.
- Prototype a self-hosted Qwen3-TTS worker (Modal / RunPod GPU) in parallel.
- If quality holds, move the free first chapter and the community library to it, which significantly cuts per-chapter cost.

---

## 4. Music & sound effects

| Model / source | License | Use |
|---|---|---|
| **ACE-Step 1.5** | **MIT**, outputs usable commercially (trained on licensed/royalty-free data per model card) | ⭐ Self-hosted **score/cue generator**. Pre-generate a mood-cue library, then cache. |
| Stable Audio Open / Stable Audio 3 | Stability Community License (free commercial use under $1M revenue) | SFX + ambiences until we reach $1M revenue, then enterprise license |
| Woosh (Sony AI) | non-commercial weights | ❌ Reference only |
| MusicGen (Meta) | non-commercial weights | ❌ |
| Licensed SFX packs + CC0 sound libraries | per-sound licenses | Seed the cached SFX library; store each sound's license |

---

## 5. App shell, player, payments

| Piece | Open-source option | License | Use |
|---|---|---|---|
| Mobile + web IAP | **RevenueCat `react-native-purchases`** (+ `-ui` paywalls) | open-source SDK | ⭐ One wallet across iOS / Android / **web billing** |
| App starter | **NativeLaunch** (Expo + Supabase + RevenueCat + OneSignal) or **Open Source Supabase Expo Template** (shared web + mobile) | check each | ⭐ Starting skeleton: auth, DB, payments, push |
| Player reference | **Audiobookshelf** server + app (Nuxt + Capacitor) | GPL-3.0 | UX reference for progress sync, offline, chapters, sleep timer. Don't copy code. Also make sure our M4B exports work in it. |
| Audio playback lib | react-native-track-player | verify | Background audio, lock screen, CarPlay / Android Auto |
| Book catalog | Project Gutenberg / Standard Ebooks | public domain | Seed the community library |

---

## 6. Recommended "backbone" assembly
```
[Expo app (NativeLaunch-style starter) + Next.js web]
        │  Supabase auth/DB · RevenueCat wallet (IAP + web) · AdMob SSV
        ▼
[API + credit ledger (ours)] ──► [Job queue]
                                    ▼
[Pipeline worker (Python, ours) built from:]
   • ingestion / chapters / M4B ........ ebook2audiobook (Apache) patterns
   • LLM script + review pass .......... Alexandria (MIT) prompts/schema
   • TTS adapters ...................... BookForge (MIT) pattern → ElevenLabs | Gemini | Qwen3-TTS (self-host)
   • music ............................. ACE-Step 1.5 (MIT) cue library
   • SFX ............................... cached library (licensed/CC0 + Stable Audio under $1M)
   • mix/master ........................ ffmpeg (ducking, loudness)
   • eval .............................. BookNLP + PDNC labeled novels
```

**Still ours to build:**
- Multi-tenant job orchestration
- Credit ledger + ads + community donations
- Consent/verification for voice cloning
- Moderation/DMCA tooling
- The sound-design layer: no open project does scene-aware SFX + score well, so this is our differentiator

## 7. Next steps
1. Clone Alexandria + ebook2audiobook locally and run 2–3 public-domain chapters to hear the baseline quality.
2. Build the attribution eval set (PDNC + our own labels) and score Alexandria-style LLM annotation vs. BookNLP.
3. Spin up a Qwen3-TTS GPU worker and compare against Gemini TTS / ElevenLabs on the same chapter (quality vs. cost).
4. Generate a 30-cue mood library with ACE-Step and test ducking under dialogue.
5. Start the app from an Expo + Supabase + RevenueCat starter.
