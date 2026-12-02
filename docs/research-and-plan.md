# AI Full-Cast Audiobook Creator — Research & Build Plan
*Prepared Nov 30, 2026. Prices checked against vendor pages that week; re-verify before committing budgets. Not legal advice.*

> **Note:** this plan predates several decisions in [`decisions-log.md`](decisions-log.md), which takes precedence. In particular:
> - The "enhanced audiobook" style replaces the full cinematic scope. Sound is light, and a full score is a possible later premium tier.
> - The private-upload question (§10.1) is decided.
> - The working name is Talevox.

---

## 1. TL;DR
- **The gap:** Most competitors are web-only, and almost none put the full cinematic layer (scene-aware SFX + music score) into an app. BookNPC is the only one that's mobile-native, but it has no SFX or music. Audibound has the full cinematic layer, but only on the web. **No competitor has a community credit economy.** A mobile-first app with a community library is open ground.
- **The biggest risk is legal, not technical:** sharing AI audio of copyrighted books with other users is copyright infringement (audio rights are licensed separately from text). **The community "produce chapters for others" feature has to be limited to public-domain, Creative Commons, or author-authorized works.** Private renders of a user's own uploads are a grey area; keep them private, never shareable.
- **Unit economics work if you route by tier:** about $1.50–2.00 cost per ~27-min chapter on Gemini TTS ("Standard") vs. about $3–3.50 on ElevenLabs v3 ("Premium"). *(Revised to ~$1.00–1.30 Standard under the enhanced-audiobook style.)* Rewarded ads pay roughly 1–4¢ per view, so ads can **top up** credits but can't realistically pay for whole chapters.
- **The community library is also a cost win:** render a public-domain book once and stream it free to everyone. Donations fund the first render.

---

## 2. Competitor landscape

| Product | Platforms | Full cast | Emotion control | SFX | Music | Free tier | Pricing model |
|---|---|---|---|---|---|---|---|
| aiaudiobooks.net | Web | Yes (137 voices: Gemini + ElevenLabs) | Bracket directions, [laugh]/[sigh] tags | Inline vocal tags only | No | 100 credits / 7 days (~12 min) | Per-character credits; ~$9–12/hr std, $33–46/hr ElevenLabs v3 |
| FullCastBook | Web | Yes (same 137-voice stack) | Bracket directions; Stable/Balanced/Creative | Vocal tags only | "BGM Ducker" tool | No free generation | Subs $9.90–$99.90/mo (400–5,800 credits) + top-ups |
| Spoken.press | Web studio | Single / dual / multi-cast | Not stated | No | No | "Free to create, pay when perfect" | Per-book; publisher API; 132 languages; distribution partners |
| ElevenLabs Audiobooks | Web | Yes, 10k+ voices, cloning | Advanced direction (Pro Studio) | Yes | Yes | Free tier | Credits; "free–~$200/book"; ElevenReader publishing (60% rev share) |
| MyNarratorAI | Web (mobile browser) | Yes | Not stated | No | No | Limited chapters/day, watermark | $5 / $10 / $25 per month; 70k public-domain library; book chat |
| BookNPC | **iOS + Android** | Cast mode, 300+ studio voices | Not stated | No | No | Unlimited single-voice device TTS | 25¢/finished hr studio; $1.99/mo ad-free; ads in free tier |
| Audibound Studio | Web | Yes, auto-cast | "Performed with emotional tone" | **Scene-aware, automatic** | **Generated score, ducked** | 5,000 credits ≈ first chapter | Pay-per-production, word-based |
| Soundbooth Theater (human-produced) | Web + own app | Human full cast (DCC "Audio Immersion Tunnel") | Human performance | Yes | Original score | First episode free | ~$3.99/episode; the quality benchmark |

**Takeaways**
- Audibound is the closest AI match to a fully cinematic vision. It's web-only and has no community features.
- BookNPC shows that mobile + ads + per-book rendering + "render once, replay offline forever" works as a consumer model.
- MyNarratorAI shows a public-domain catalog is a strong free on-ramp.
- The industry-standard voice stack is Gemini TTS (cheap) + ElevenLabs (premium).
- Audible/ACX still don't accept AI narration, so the main value is personal listening and indie distribution (Spotify, Google Play, Kobo, etc.).

---

## 3. Legal & policy guardrails

### Copyright
- Audio and text rights are licensed separately. Publishers successfully sued Audible over Captions (2019–2020), and AI-narrated uploads of bestsellers on YouTube are being actively targeted.
- **Community library (shareable):** only public-domain works (Project Gutenberg, Standard Ebooks; US public domain = pre-1931 as of 2026), CC-licensed works, and works uploaded by verified authors or rights-holders who grant a license.
  - Add a rights attestation, DMCA agent registration, takedown flow, and repeat-infringer policy.
- **Private library (user's own uploads):** private to the uploader, no share links, no public listing, no "donate credits for this book." Block DRM-protected files and don't help strip DRM.
  - Get a lawyer's opinion on this tier. Competitors (BookNPC, aiaudiobooks) operate it, but it's untested.
- **Voices:** no cloning of real people without consent and verification. Use only provider voices licensed for commercial use. ElevenLabs' free tier has no commercial license.

### App store payments
- **iOS:** credits that unlock digital functionality must be sold via Apple IAP (15% small-business rate / 30%). IAP credits **may not expire**, and you need restore/sync. In the US storefront you can now also link out to web checkout (Stripe).
- **Google Play:** Play Billing is required for digital goods in most regions. US alternative-billing options are evolving; check the current policy at launch.
- **Gifting / "donating" credits** to other users is allowed via IAP currency (Apple permits tipping digital content providers with IAP currency).
  - **Do not allow cashing credits out for money at launch.** That creates money-transmitter, tax (1099), and store-policy problems.
- **Rewarded ads:** standard practice (AdMob, AppLovin MAX, Unity). Use server-side verification (SSV) callbacks, daily caps, and fraud checks.

---

## 4. Product definition

### Personas
1. **Listener** turns a book into a performed listen. The free hook is the first chapter.
2. **Indie author** produces their own book and exports M4B to distribute.
3. **Community producer** curates and produces public-domain classics, earns donated credits and reputation.

### MVP feature set (v1)
- Upload EPUB / TXT (later DOCX, PDF with text layer, MOBI/FB2). Detect chapters automatically.
- **AI casting:** detect characters, attribute every quote to a speaker, infer age/gender/accent/personality, and assign voices. The user can recast or preview any role and regenerate any line. See [`specs/voice-consistency.md`](specs/voice-consistency.md).
- **Performance:** per-line emotion and delivery tags (whisper, shout, sarcastic, trembling…), plus vocal non-verbals ([laugh], [sigh]).
- **Sound (enhanced style):** processed voices for in-world systems/AIs, occasional signature SFX, and music stings at chapter openings and scene breaks.
- **Player:** chapter list, synced transcript highlight, sleep timer, speed, offline download, CarPlay/Android Auto, lock-screen controls.
- **Credits wallet:** free first chapter + signup credits, rewarded ads, IAP/Stripe packs, optional subscription.
- **Community library:** public-domain catalog, "Request a book," producers claim chapters, listeners donate credits per chapter, finished books stream free.
- **Export:** M4B with chapter markers and cover (author tier), MP3 per chapter.

### Later (v2+)
"Cinematic" production level (ambience beds + underscore), multitrack editor (voice / SFX / music stems), pronunciation dictionary, AI cover art, translation/dubbing into other languages, book Q&A chat, voice design, author storefront and distribution, creator leaderboards and badges.

---

## 5. Production pipeline (the core IP)

```
Ingest ─► Parse ─► Script ─► Cast ─► Render voices ─► Sound design ─► Mix/master ─► Package
```

1. **Ingest:** EPUB via an EPUB parser, then clean HTML to text. Strip front/back matter. Split into chapters and paragraphs. Hash the content so identical books can be deduplicated (shared cache).
2. **Script (LLM pass, chapter-level with series-level context):**
   - Character roster plus aliases ("Mr. Darcy" = "Darcy" = "Fitzwilliam"), resolved against the Series Bible.
   - Speaker attribution for every quote, including implicit attribution in back-and-forth dialogue.
   - Narration vs. dialogue segments, each with emotion/intensity/pace tags.
   - Sparse cues: scene breaks, chapter openings, system/AI voices, signature moments.
   - Output: a structured JSON script stored per chapter so it can be edited and re-rendered line by line.
3. **Cast:** match the roster to the voice catalog by attributes, then lock the voices (see the voice-consistency spec).
4. **Render voices:** synthesize per speaker run and keep each clip so single lines can be regenerated.
   - Gemini TTS multi-speaker caps at 2 speakers per request, so do your own per-voice synthesis and stitching.
   - ElevenLabs v3 for the Premium tier.
   - Store word timestamps for transcript sync.
5. **Sound design:** a small cached library of stings, signature SFX, and FX presets (radio, system AI, etc.).
6. **Mix/master** (ffmpeg workers):
   - Light ducking under voice, room-tone gaps.
   - Loudness normalize to −18 to −16 LUFS for mobile listening; ACX-style −20 to −23 RMS profile for export.
   - "Clean" (voice-only) production level available.
7. **Package:** HLS/AAC streams for the app; M4B/MP3 export. Stream progressively: the first scene plays while the rest renders.

**Quality bar to beat:** speaker attribution accuracy (the #1 complaint on competitors) and consistent character voices across chapters. Build an internal eval set of ~30 public-domain chapters with hand-labeled speakers.

---

## 6. Recommended tech stack

| Layer | Choice | Why |
|---|---|---|
| Mobile | **Expo / React Native** (TypeScript) | One codebase for iOS + Android; good audio (react-native-track-player) for background, CarPlay/AA, offline |
| Web | **Next.js** sharing a TS package with mobile | Studio/editor on desktop, marketing/SEO pages for each community book |
| Backend/DB/Auth | **Supabase** (Postgres, auth, row-level security, pgvector) | Fast to build; Google/Apple sign-in |
| Job orchestration | Queue + workers (Inngest / Trigger.dev / Temporal, or Cloud Run jobs) | Long-running, retryable per-line render jobs |
| Audio workers | Containerized ffmpeg on Cloud Run / Fly.io | Mixing, ducking, loudness, packaging |
| Storage/CDN | **Cloudflare R2** + CDN | No egress fees, important for free streaming of community books |
| LLM (script pass) | Claude / Gemini via API, structured JSON output | Attribution + cue tagging |
| TTS | Gemini Flash TTS (Standard), ElevenLabs v3 (Premium), self-hosted Qwen3-TTS later; provider abstraction | Price/quality tiers; swap vendors as prices move |
| SFX / music | Small licensed/cached library; ACE-Step for stings | Cost control |
| Payments | **RevenueCat** (iOS/Android IAP + web billing); one server-side credit ledger | Cross-platform wallet; IAP credits never expire |
| Ads | **AdMob** or **AppLovin MAX** rewarded video with server-side verification | Reward only on verified callbacks |
| Analytics | PostHog | Funnels: signup → first chapter → paid |

**Credit ledger:** an append-only double-entry table (grant, purchase, ad_reward, donation_in/out, spend, refund), with credit types separated by source. Purchased credits never expire. Promotional credits can expire if that's disclosed.

---

## 7. Unit economics (estimates)
Assumptions: average chapter ≈ 4,000 words ≈ 23k characters ≈ 27 min. Average novel ≈ 90k words ≈ 10 hrs.

| Cost item (per chapter) | Standard (Gemini Flash TTS) | Premium (ElevenLabs v3) |
|---|---|---|
| Voice | ~$0.36 now → ~$0.73 from Jan 1, 2027 ($9→$18 per 1M audio tokens; 25 tokens/sec) | ~$2.30 ($0.10 / 1k chars) |
| LLM script pass | ~$0.20–0.30 | ~$0.20–0.30 |
| Music + SFX (enhanced style) | ~$0.10–0.20 | same |
| Compute/storage | ~$0.05 | ~$0.05 |
| **Total** | **≈ $1.00–1.30** | **≈ $2.70–2.90** |

**Suggested retail** (competitors are at ~$9–12/hr standard and $33–46/hr ElevenLabs v3):
- 1 credit = $0.01 of retail value.
- Standard ≈ 900 credits/hr (~$9) → chapter ≈ 400 credits.
- Premium ≈ 3,000 credits/hr (~$30).
- After Apple/Google's 15–30% cut this leaves a healthy gross margin.
- Packs: $4.99 = 500 credits; $19.99 = 2,200; subscription $9.99/mo = 1,200 credits + ad-free.

**Free first chapter:** costs about $1.00–1.30 per new user (Standard). Protect it with Google/Apple sign-in, device attestation (App Attest / Play Integrity), and one free chapter per account/device.

**Rewarded ads (assumption; verify with ad network quotes):** US rewarded-video eCPM is roughly $10–40, i.e. ~1–4¢ per view, and lower internationally. Grant ~10–25 credits per view, capped at ~5–10 views/day. Ads keep free users engaged and pay for a chapter every week or two. They are not a full funding source.

**Community economics:** a public-domain book is rendered once, then streamed to unlimited listeners at only CDN cost. Donations flow into a per-book pot. The producer who claims a chapter spends the pot's credits to render it and earns reputation plus a small credit bonus. Listeners stream free, with ads.

---

## 8. Roadmap

| Phase | Duration | Deliverable |
|---|---|---|
| 0. Validate | 2–3 wks | Landing page + waitlist; 3 public-domain sample chapters (e.g. Sherlock Holmes, Dracula, Pride & Prejudice); lawyer consult on copyright tiers; ad/IAP policy check |
| 1. Pipeline prototype | 4–6 wks | Back-end pipeline: EPUB → script JSON → Series Bible → voices → light sound → mixed chapter; speaker-attribution eval set |
| 2. Web MVP | 6–8 wks | Upload, auto-cast, recast, line regen, player, credits, free first chapter, public-domain catalog |
| 3. Mobile apps | 6–8 wks (overlaps phase 2) | Expo app: library, player (background/offline/CarPlay), RevenueCat IAP, rewarded ads, onboarding → TestFlight / Play internal test |
| 4. Community | 4–6 wks | Book requests, chapter claiming, donations, producer profiles, moderation/DMCA tools |
| 5. Launch & iterate | ongoing | App Store/Play launch, SEO pages per community title, Reddit/Discord/BookTok seeding, author tier + M4B export |

Realistic MVP-to-store: **~4–6 months** with 1–2 strong devs using AI coding tools heavily, longer solo.

### Fixed/startup costs (rough)
- Apple Developer $99/yr; Google Play $25 one-time.
- Lawyer review: ToS/DMCA/privacy, ~$2–5k.
- Licensed SFX/music: a few hundred dollars.
- Infra in early months: ~$100–500/mo before usage.
- API usage scales with free chapters given away. Budget e.g. 1,000 signups × $1.30 ≈ $1.3k.

---

## 9. Key risks & mitigations
| Risk | Mitigation |
|---|---|
| Copyright claims from shared content | Public-domain/licensed-only community library; private uploads non-shareable; DMCA process |
| TTS price changes (e.g. Gemini doubling Jan 2027) | Provider abstraction, tiered pricing, credits priced per finished hour not fixed to vendor |
| Free-tier abuse | Device attestation, sign-in requirement, per-device limits, ad SSV |
| Speaker misattribution / voice drift | Series Bible, eval set, voice locks, embedding QA, one-tap recast and line regen |
| App review rejection (credits/ads/gifting) | IAP for all in-app credit sales, no cash-out, clear disclosures, non-expiring purchased credits |
| Crowded market | Differentiate on mobile + consistent full cast + community + free classics catalog |

---

## 10. Open decisions
1. ~~Private uploads of copyrighted books~~ **Decided:** allowed for personal listening only (see decisions log).
2. **Launch voice tier:** Standard-only or Standard + Premium?
3. **Build approach:** solo with AI coding tools, hire 1–2 contract devs, or agency?
4. ~~Name & brand~~ **Working name:** Talevox (provisional).
5. **Primary audience at launch:** listeners (consumer app) vs. indie authors (production tool)?
