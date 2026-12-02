# Free Voice Library Plan
*Talevox · Dec 2, 2026. Licenses and prices checked this date; re-verify before launch. Not legal advice.*

**Goal:** a library of high-quality character voices Talevox can use commercially **without per-character fees**, for the free tier, the first free chapter, and the community library.

## Recommendation (three layers)

### 1. Kokoro-82M: available today, runs on CPU
- **License:** Apache-2.0 (code + weights). Trained only on permissive/public-domain audio.
- **Voices:** 54 voices across 8 languages (28 English: American/British, female/male).
- **Cost:** runs on an ordinary CPU, so it's near-free to self-host. The API market rate is about $0.06 per finished hour.
- **Limits:**
  - No emotion/direction control.
  - No cloning or voice design.
  - Not updated since Aug 2025.
- **Use for:** instant previews, minor/extra characters, a "Clean" budget narrator.
- **Proof:** sample scene and full voice lineup rendered in our workspace (`scripts/kokoro_sample.py`).

### 2. Qwen3-TTS: the real "premium free" library (owned voices)
- **License:** Apache-2.0 for the whole family (Base, CustomVoice, VoiceDesign).
- **Voices:**
  - 9 expressive preset voices with emotion/style instructions.
  - **VoiceDesign**, which creates brand-new voices from a text description.
  - 3-second cloning in the Base model.
- **Plan:**
  1. On a rented GPU (RunPod / Modal, roughly $1–2/hr), use VoiceDesign to create **~60 original Talevox voices** covering narrators, heroes, villains, kids, elders, accents, and creatures.
  2. Keep a 10–20 s reference clip + transcript for each, stored as `voice_locks` per the voice-consistency spec.
  3. Render chapters with the Base model cloning from those fixed references. This gives consistency, and instructions add emotion.
- **Result:** Talevox *owns* a distinctive free voice catalog. It costs only GPU time, involves no real person's likeness, and competitors don't have it.
- **Limits:** 10 languages; needs a GPU for production speed.

### 3. Paid fallback: Gemini TTS (paid tier only)
- Cheap (~$0.81/hr at current Flash TTS pricing) and expressive. Keep it as the hosted "Standard" option while the self-hosted library is built.
- **Don't run the product on the Gemini *free* tier:**
  - Google uses free-tier inputs/outputs to improve its products.
  - Free-tier use isn't allowed for apps serving EEA/Swiss/UK users.
  - Google's terms (Sept 2025 version) also bar API apps likely to be used by under-18s. This needs checking against the current terms before relying on Gemini at all.

### Not suitable as a free source
- **Google Cloud Chirp 3 HD:** a free monthly quota of 1M characters (about one book), then $30 per 1M. Fine for tests only.
- **ElevenLabs free plan:** no commercial license.
- **Non-commercial models** (F5-TTS, XTTS, Fish S2, Higgs): reference only.

## Next steps
1. Liana picks favorite Kokoro voices from the lineup for narrator and minor-character defaults.
2. Write ~60 voice descriptions for the Talevox library (character archetypes × accent × age).
3. Set up a GPU worker (RunPod or Modal account needed) and run Qwen3-TTS VoiceDesign over the descriptions. Generate a sample of each voice reading the same passage for review.
4. Approved voices become the **free tier** in the voice catalog (`voices.tier = 'free'`, provider `qwen3-tts` / `kokoro`).
