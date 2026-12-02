# Addendum — Voice System & App Name
*Companion to `research-and-plan.md` (Nov 30, 2026). Not legal advice. The working name has since been set to **Talevox** (see `decisions-log.md`); section B is kept as background.*

---

## A. Three-tier voice system

Every voice, whatever its source, is one record in a single **Voice catalog**. The casting engine picks only from voices the user has access to. When a role would sound better with a premium voice, it suggests an upgrade.

```
Voice { id, provider, provider_voice_id, tier: free | premium | byo,
        owner_user_id?, license, consent_record_id?, gender, age, accent,
        timbre/personality tags, languages, sample_url, per_hour_credit_rate }
```

### 1. Free voices (included)
- A curated set of about 40–80 character voices: narrators, kids, elders, villains, accents. They come from the Standard provider (Gemini TTS prebuilt voices plus "voice design" personas, where the provider allows that).
- Cost is covered by the normal chapter credit rate, with no unlock fee.
- Tag every voice well (age, gender, accent, energy) so auto-casting works with zero user effort.

### 2. Premium voices (sold by the platform)
- **Library premium:** ElevenLabs v3 voices offered through the API.
  - Priced as a higher per-finished-hour credit rate (≈3× Standard), because the API cost is per character.
  - Optionally add a small one-time "add to my cast" unlock.
- **Exclusive / signature voices** (later): commission real voice actors to record clone-training data under a written license with revenue share.
  - These are the moat, since competitors can't offer them.
  - Sell them as a one-time unlock (e.g. 500–1,500 credits) plus the premium rate.
- **Packs:** "Fantasy Ensemble," "Noir Detective Cast," "British Period Drama." This is a good IAP merchandising unit.
- On iOS/Android, unlocks must be bought with IAP-purchased credits (or IAP directly), the same as other credits.

### 3. Bring your own voice (BYO)
Three ways in, all through a **provider adapter** so new vendors plug in later.

**a) Upload a sample → instant clone**
- The user uploads 1–3 min of clean audio. You create an instant voice clone through the provider's API (e.g. ElevenLabs instant voice cloning) under your account, tagged to that user and private.
- **Consent gate:**
  - The user attests it's their own voice, or uploads written permission from the speaker.
  - For "my own voice," do live verification: read a randomized sentence, then compare the speaker embedding to the upload.
  - Block public figures and celebrities. ElevenLabs also runs its own safeguards.
- **Watch out:**
  - Provider plans cap custom-voice slots. Thousands of user clones on one account will hit those caps, so plan for an enterprise agreement or slot recycling (delete clones not used in X days).
  - Voice recordings and voiceprints are **biometric data**: sensitive personal information under CCPA/CPRA, and written-consent territory under Illinois BIPA (a high-litigation law). You need explicit consent, a retention schedule, deletion on request, and no use for training.

**b) Connect your ElevenLabs account (or similar)**
- The user pastes their own ElevenLabs API key. ElevenLabs appears to offer API keys rather than a consumer OAuth "connect" flow; verify at build time.
- Import their voices, including Professional Voice Clones they've already verified with ElevenLabs.
- Render their characters **on their account, billed to them.** You charge a reduced "pipeline" rate covering the script/LLM pass, SFX, music, and mixing. This is attractive to power users and authors.
- Store keys encrypted (KMS), never return them to the client, let users revoke them, and use restricted/scoped keys where the provider supports them.

**c) Other cloning providers**
- Add vendors with voice-cloning APIs over time through the same adapter (API key + voice import).
- Pick vendors by quality, price, and whether their terms allow this use.

### Usage rules for BYO voices
- A BYO voice is usable **only in its owner's projects**.
- **Community-library productions** may use only platform-licensed voices (free or premium), or a producer's *verified own* voice that they explicitly license to that production. This keeps cloned voices of non-consenting people out of public audio.
- Label AI-generated and cloned-voice audio. Keep a provenance log of which voice and consent record went into each render.

### Pricing summary (credits per finished hour, indicative)
| Voice tier | Rate | Notes |
|---|---|---|
| Free (Standard) | ~900 | Default auto-cast |
| Premium library | ~3,000 | Can mix: e.g. premium narrator + free side characters, priced per line |
| Exclusive signature | ~3,000 + one-time unlock | Revenue share to voice actor |
| BYO clone on platform account | ~3,000 | Same cost basis as premium |
| BYO via user's own ElevenLabs key | ~300–500 | Pipeline only; TTS billed by ElevenLabs to user |

Mixed casts are billed per line by voice tier. Show a live cost estimate before rendering.

### Roadmap placement
- **MVP:** free voices + premium library voices.
- **Phase 4:** connect your ElevenLabs key (simplest BYO, no biometric storage on your side beyond what you import).
- **Phase 5:** upload-and-clone, with the full consent/verification flow and a lawyer-reviewed biometric policy. Exclusive voice-actor voices after that.

---

## B. App name (background)

Criteria: evokes a cast/performance (not just "AI reader"), short, works as an app icon and a verb-ish brand, and isn't too close to competitors (avoid "-bound," "Fable," "Spoken," "Narrator," "Cast").

| Name | Why it works | Concerns |
|---|---|---|
| **Troupe** | A troupe is a company of performers: full cast plus community in one word. | Common word; domains may be taken. A Robert Jackson Bennett novel is titled *The Troupe* (SEO noise). |
| **Dramatis** | From *dramatis personae*, the cast list. Distinctive, ownable, literary. | Slightly harder to spell/say. |
| **Talewright** | Like *playwright*: you craft tales. Good for the creator side. | Less listener-friendly. |
| **Encore** | Performance + "listen again." Upbeat. | Very common trademark word. |
| **Storystage** | Self-explanatory. | Generic; weaker brand. |
| **Ensemble** | Full cast, collaborative. | Common word, used by other apps. |

Any final name needs:
1. USPTO trademark search in Class 9 (software) and Class 41 (entertainment / audiobooks).
2. App Store + Google Play name search.
3. Domain availability.
4. Social handles.
