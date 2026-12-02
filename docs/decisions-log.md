# Decisions Log — AI Audiobook Creator
*Running record of product decisions. Newest at top.*

## 2026-12-02

### Full cast confirmed (decided)
- Each character gets its **own distinct AI voice**, plus a narrator voice.
- The *Dungeon Crawler Carl* reference is about overall feel and production level. It doesn't mean one narrator doing every voice; Jeff Hays just happens to do that unusually well.
- Quality goal: character voices should feel as distinct, consistent, and full of personality as a great human narrator's. That means:
  - stable casting across chapters and books in a series
  - strong per-line emotion direction
  - easy one-tap recasting

### Production style: "enhanced audiobook," not audio drama (decided)
- **Target feel:** closer to the *Classic* Audible edition of *Dungeon Crawler Carl* than to Soundbooth's full-cast, fully scored "Audio Immersion Tunnel."
- **What that means for the product:**
  - **Unabridged, verbatim text.** The book is read as written, including narration and "he said" tags. No script adaptation or rewriting into a drama.
  - **A narrator voice plus a distinct AI voice for every character.**
  - **Light, purposeful sound:**
    - processed voices for in-world systems, AIs, magic, phone, or radio
    - an occasional signature effect on key moments
    - a music sting at chapter openings and scene breaks
  - No wall-to-wall SFX beds and no continuous score.
- **Proposed production levels:**
  - **Clean:** voices only.
  - **Enhanced (default):** voices + light effects + chapter/scene stings.
  - **Cinematic:** a later premium option with ambience beds and an underscore.
- **Pipeline impact:**
  - The LLM pass marks only *high-value* cues: system/AI voices, signature moments, scene breaks. It doesn't mark every footstep.
  - The SFX and music libraries can be much smaller.
  - Ducking and mixing get simpler.
  - There's less risk of cheesy or distracting AI sound design.
- **Cost impact:** the music and SFX share of per-chapter cost drops from roughly $0.75 to roughly $0.10–0.20. The Standard chapter estimate falls from ~$1.50–2.00 to ~$1.00–1.30 (mostly voice + LLM).

## 2026-11-30

### Working name: **Talevox** (provisional)
- Penciled in as the working name. Liana isn't sold on it, and it may change before launch.
- Quick check (Nov 30): no existing "Talevox" product found.
  - Closest name is **Telavox**, a Swedish business-telephony company. It's a different category, but the spelling is one letter-swap away, so flag it for the trademark attorney.
  - Still to check: USPTO (Class 9 + 41), App Store / Google Play, domains (talevox.com / .app / .ai), and social handles.
- Use "Talevox" in mockups and docs for now. Avoid buying paid branding assets (logo, trademark filing) until the name is final.
- Rejected or unavailable names:
  - Audibooks: too close to Audible.
  - FullCast: FullCastBook and others use it, and it's a generic industry term.
  - HearMe: an existing emotional-support app.
  - BoothBooks: workable, but close to the Soundbooth Theater / AudioBooth space.

### Copyright model (decided)
- **Community library:** must stay within copyright law. Only public-domain works, Creative Commons works whose license allows audio adaptations, and works uploaded by verified authors or rights-holders who grant a license. Credit donations, chapter claiming, and public streaming are available **only** for these books.
- **Private library:** users **may** upload copyrighted books they own, such as EPUBs or text files, and produce full-cast audiobooks for **personal listening only**.
  - No share links, public listing, export for sale, or credit donations on these titles.
  - Downloads stay in-app (encrypted/offline only), with no raw M4B/MP3 export. The exception is books the user attests they hold the rights to, such as authors producing their own work.
  - DRM-protected files are blocked, and the app gives no help stripping DRM.
  - The terms of service state personal-use-only. Add DMCA agent registration, a takedown process, and a repeat-infringer policy.
  - Get a lawyer to review this tier before launch.

### Still open
- Launch voice tiers: Standard only, or Standard + Premium.
- Build approach: solo with AI tools, contract devs, or an agency.
- Primary launch audience: listeners or indie authors.
- Final app name. Talevox is provisional; alternates are below.

### Name candidates (expanded list)
**Theater / cast**
- Troupe
- Dramatis
- Libretto
- Matinee
- Limelight
- Footlights
- Ovation
- Green Room
- Castlist
- Encore

**Story + sound**
- Earshot
- Ink & Echo
- Talesong
- Storyscape
- Lorewave
- Chapterhouse
- Bookstage
- Soundstage Stories
- HearTale
- Hearthsong

**Coined / ownable**
- Talevox (current working name)
- Voxtale
- Vivoce
- Dramio
- Castora
- Narrova

**Community**
- Story Guild
- Chorus
- Hearth
- Commons Audio

**Avoid (existing brands or trademarks):**
- Playbill
- Fireside
- Campfire
- Fable
- Spoken
- HearMe
- FullCast
- Soundbooth
- Anything with "Audible," "Audiobooks," or "Narrator"

Every name still needs a USPTO search (Class 9 + 41), an App Store / Google Play search, and domain and social-handle checks.
