# Talevox *(working name)*

Full-cast AI audiobooks from any EPUB or text file. A narrator plus a distinct AI voice for every character, performed with emotion, with light, purposeful sound design. Web + iOS + Android.

> Status: **design phase**. This repo holds the product research, decisions, specs, and the mobile app UI (sample data, no backend yet). No application code yet.

## Product in one paragraph
Upload a book and Talevox detects every character, casts a consistent voice for each, and renders an unabridged "enhanced audiobook." The target feel is the Classic Audible edition of *Dungeon Crawler Carl*, not a full audio drama: processed voices for in-world AIs and systems, occasional signature effects, and music stings at chapter and scene breaks. Users start free (first chapter or starter credits), then earn credits by watching ads, buying credits, or producing chapters for the community library, where listeners donate credits to fund public-domain and author-licensed books.

## Docs
| Doc | What's in it |
|---|---|
| [docs/decisions-log.md](docs/decisions-log.md) | **Source of truth** for decisions made so far (copyright model, production style, full cast, working name). Newest at the top |
| [docs/research-and-plan.md](docs/research-and-plan.md) | Competitor research, legal/app-store guardrails, MVP scope, pipeline, tech stack, unit economics, roadmap |
| [docs/voices-and-naming.md](docs/voices-and-naming.md) | Three-tier voice system (free / premium / bring-your-own) and early naming research |
| [docs/open-source-backbone.md](docs/open-source-backbone.md) | Open-source projects and models we can build on, with licenses |
| [docs/specs/voice-consistency.md](docs/specs/voice-consistency.md) | Spec: the "Series Bible" (character registry, identity resolution, voice locking, drift QA) |
| [db/schema.sql](db/schema.sql) | Draft Postgres/Supabase schema for the voice-consistency spec |
| [docs/free-voices.md](docs/free-voices.md) | Plan for a no-per-character-fee voice library (Kokoro now, owned Qwen3-TTS voices next) |
| [app/index.html](app/index.html) | Mobile web app UI (Home, Create, Cast sheet, Player, Wallet) with sample data, live at https://talevox.netlify.app |

Where an older doc conflicts with the decisions log, the decisions log wins. For example, research-and-plan predates the "enhanced audiobook" decision, which reduced the cinematic SFX/score scope and cost.

## Key decisions so far
- **Copyright:** the community library is public-domain, CC, or author-licensed only. Private uploads of owned books are allowed for personal listening only: no sharing, selling, or export.
- **Style:** enhanced audiobook (verbatim text, light sound), not audio drama. "Cinematic" is a possible later premium tier.
- **Cast:** narrator + a distinct AI voice per character, locked for consistency across a whole series.

## Planned stack
Expo/React Native + Next.js · Supabase (Postgres, auth, pgvector) · Python pipeline workers + job queue · ffmpeg · Cloudflare R2 · RevenueCat (IAP + web billing) · AdMob rewarded (SSV) · Gemini TTS / ElevenLabs / self-hosted Qwen3-TTS.

## Roadmap
0. Validate: sample chapters, lawyer consult
1. Pipeline prototype
2. Web MVP
3. Mobile apps
4. Community
5. Launch

See [research-and-plan §8](docs/research-and-plan.md).

---
*Not legal advice. Prices and licenses were checked Nov–Dec 2026; re-verify before relying on them.*
