# Spec — Character Voice Consistency ("Series Bible")
*Talevox · Dec 2, 2026 · Status: draft v1*

**Goal:** every character sounds like the *same person*:
- on every line
- in every chapter
- in every book of a series
- even when different community producers render different chapters

Voice drift and mis-cast lines are the #1 thing that breaks immersion in AI audiobooks. This spec makes consistency a system guarantee instead of a hope.

---

## 1. Core idea: the Series Bible
Every book belongs to a **Series** (a standalone book is a series of one). The series owns a **Character Registry**, the single source of truth for who each character is and exactly how they sound.

```
Series ──< Book ──< Chapter ──< Line
   │
   └──< Character ──< Alias
            │
            └── VoiceLock (voice + engine + settings + reference clip)
```

- Casting happens **once per series**, not per book or chapter.
- When book 2 is uploaded and linked to the series, the registry loads automatically and **only new characters get cast**.
- Community titles share one Series Bible, so every producer who claims a chapter is forced onto the locked cast.

---

## 2. Character record
| Field | Purpose |
|---|---|
| `canonical_name` | "Princess Donut" |
| `aliases[]` | "Donut", "the cat", "Her Majesty". Used for identity matching |
| `role_tier` | `narrator` · `major` · `recurring` · `minor` · `extra` |
| `profile` | age range, gender presentation, accent/dialect, personality, speech quirks (e.g. "imperious, dramatic, overly formal"), species/type (human, cat, AI, monster) |
| `voice_brief` | Natural-language voice description written by the LLM, e.g. "posh British, high-pitched, theatrical, haughty but warm underneath". Used to design or recreate the voice |
| `voice_lock` | see §4 |
| `fx_preset` | Optional effect chain: `system_ai`, `radio`, `telepathy`, `monster`, `phone`… (DCC-style processed voices) |
| `pronunciations` | Name and term lexicon applied to this character's lines and to mentions of them |
| `first_appearance`, `line_count` | Appearance stats, used to promote minor characters to recurring |
| `status` | `active`, `merged_into:<id>`, `retired` |

---

## 3. Identity resolution (making sure "Donut" is always Donut)
The main failure mode: the LLM invents "Mrs. Donut" as a new character in chapter 9, or credits Carl's line to Mordecai.

**Per-chapter attribution pass:**
1. Send the LLM the chapter text **plus the current registry**: names, aliases, a one-line profile, and the last few lines each character spoke.
2. The LLM must return a `character_id` **from the registry** for every dialogue line. If no match fits, it returns `NEW` with evidence (see the JSON contract in §8).
3. **Resolution rules:**
   - Exact or alias match → existing character.
   - Fuzzy name match (titles, nicknames, misspellings) → existing character, flagged for review if confidence < 0.8.
   - `NEW` named character → create a `minor` record, auto-cast from the extras pool, and promote to `recurring` on a second appearance or more than 10 lines.
   - Unnamed one-offs ("the guard", "a woman in the crowd") → scene-scoped `extra`, never assigned a major cast voice.
4. **Second "review" pass:** the LLM re-checks low-confidence and implicit-dialogue lines (back-and-forth with no "he said"), using the conversation turn order. This mirrors Alexandria's review pass.
5. **Human-in-the-loop UI:**
   - A color-coded transcript by speaker.
   - Tap a line to reassign it.
   - **Merge** two characters (aliases combine and future lines follow).
   - **Split** a character.
   - Corrections feed back into the registry, so later chapters get them for free.

**Eval:** score attribution accuracy against labeled public-domain novels (PDNC dataset + our own labels) before every prompt or model change. Target ≥95% on explicit quotes and ≥85% on implicit quotes.

---

## 4. Voice locking (making sure Donut always *sounds* like Donut)
Once a character's voice is approved, or their first chapter renders, the voice is **locked**. A lock pins everything that affects the sound:

```json
VoiceLock {
  "provider": "elevenlabs | gemini | qwen3-tts | byo-elevenlabs",
  "model_version": "eleven_v3@2026-10",       // pinned; never "latest"
  "provider_voice_id": "…",
  "settings": { "stability": 0.45, "similarity": 0.8, "style": 0.3, "speed": 1.0 },
  "reference_clip_url": "r2://voices/…/ref.wav", // 10–20 s canonical sample
  "reference_text": "…",                          // transcript of that clip
  "reference_embedding": [ … ],                   // speaker embedding for QA
  "seed": 1234,                                    // where the engine supports it
  "locked_at": "…", "locked_by": "user|auto"
}
```

**Rules:**
- **Never reuse a major or recurring character's voice for another character** in the same series. Extras use a separate pool.
- **Changing a locked voice** shows a choice: "Re-render the past chapters for this character (≈N credits)" or "Change from here forward."
- **Model updates:** if a provider retires or changes a model version, flag the affected series. Re-render from the stored `voice_brief` + `reference_clip`, then QA against the stored embedding before swapping.
- **Zero-shot/clone engines** (Qwen3-TTS, BYO clones): always condition on the *same* canonical reference clip and transcript. Never use a fresh sample each time; that is the biggest source of drift.
- **Cross-engine portability:** because each character stores a `voice_brief` + `reference_clip`, a voice can be rebuilt approximately on another engine. Example: a free-tier render on Qwen3-TTS, then a Premium re-render on ElevenLabs.

---

## 5. Rendering for consistency
- Render per **speaker run**: consecutive lines by the same character in one call, not word fragments. This gives the model enough context for stable prosody.
- Pass neighboring text/context to the engine where supported (ElevenLabs accepts previous/next text and request stitching). This keeps tone continuous across a cut.
- Per-character loudness normalization, so no one gets suddenly louder or quieter.
- Emotion comes from **per-line direction tags** (sarcastic, panicked, whisper), *not* from changing the voice. The identity stays fixed and only the performance varies.

---

## 6. Automated drift QA
After every rendered line:
1. Compute a speaker embedding of the clip with an open-source speaker-verification model (e.g. SpeechBrain ECAPA).
2. Compare it to the character's `reference_embedding` using cosine similarity.
3. Then act on the score:
   - **Below threshold** (tuned per engine, ~0.75 to start): auto-regenerate up to 2× with the same lock.
   - **Still failing:** flag the line in the review UI.
   - **Too close to *another* character's embedding:** flag it as a likely misattribution or voice collision.
4. Dashboard metric: % of lines passing on first render, per engine. Use it to compare engines and catch provider regressions.

---

## 7. Casting for contrast
At cast time, and when adding new characters:
- Build a **co-occurrence map**: which characters share scenes and dialogue exchanges.
- Characters who talk to each other must have voice embeddings at least a minimum distance apart. If not, the caster proposes an alternative voice.
- Vary at least one obvious dimension between frequent scene partners: pitch range, accent, age, or pace.
- Show the user a **cast sheet**: each character with a 5-second sample *reading one of their own lines*, plus a "similar to…" warning where two voices are close.

---

## 8. LLM attribution output contract (per chapter)
```json
{
  "chapter_id": "…",
  "lines": [
    {
      "line_no": 42,
      "type": "dialogue | narration | thought | system",
      "text": "…exact verbatim text…",
      "speaker": { "character_id": "chr_donut" | "NEW", "confidence": 0.93 },
      "new_character": { "name": "…", "evidence": "…", "profile_guess": { … } },  // only if NEW
      "direction": { "emotion": "indignant", "intensity": 0.7, "pace": "fast", "volume": "loud" },
      "fx": "system_ai | null",
      "cue": "scene_break | chapter_open | signature_sfx:<tag> | null"
    }
  ],
  "registry_updates": [ { "character_id": "chr_donut", "add_alias": "Her Royal Highness" } ]
}
```
- `text` must be **verbatim** (unabridged rule). The validator rejects any line whose text doesn't match the source span.
- `cue` stays sparse, per the "enhanced audiobook" style decision.

---

## 9. Database tables (Postgres / Supabase)
See [`db/schema.sql`](../../db/schema.sql) for the full draft DDL. Summary:

```sql
series(id, owner_id, title, visibility, created_at)
books(id, series_id, title, order_in_series, source_hash, rights_tier)
chapters(id, book_id, idx, title, status)
characters(id, series_id, canonical_name, role_tier, profile jsonb,
           voice_brief text, fx_preset text, pronunciations jsonb,
           status text, merged_into uuid, first_chapter_id, line_count int)
character_aliases(id, character_id, alias text, source text)      -- unique(series_id, lower(alias))
voices(id, provider, provider_voice_id, tier, owner_id, license, attributes jsonb)
voice_locks(id, character_id, voice_id, model_version, settings jsonb,
            reference_clip_url, reference_text, reference_embedding vector,
            seed int, locked_at, locked_by, superseded_by uuid)
lines(id, chapter_id, line_no, type, text, character_id, confidence,
      direction jsonb, fx text, cue text, needs_review bool)
line_renders(id, line_id, voice_lock_id, audio_url, duration_ms,
             similarity real, attempt int, passed bool, created_at)
```
Use `pgvector` for embeddings. Lines link to `voice_lock_id`, so we always know exactly which lock produced each clip.

---

## 10. Build order
1. Registry + alias tables + LLM attribution contract with registry-in-context (Phase 1 pipeline prototype).
2. Voice locks + reference clip generation + speaker-run rendering.
3. Embedding QA loop (SpeechBrain) + auto-regenerate.
4. Review UI: speaker-colored transcript, reassign, merge/split, cast sheet with similarity warnings.
5. Series linking for book 2+ and community-shared bibles.
6. Model-version drift monitoring and re-render tooling.

**Test plan:** run a public-domain series with recurring characters (e.g. two *Sherlock Holmes* collections) through the pipeline.
- Verify Holmes and Watson keep the same locks across books.
- Verify embedding similarity stays above threshold.
- Verify that injected alias variants ("Mr. Holmes", "my friend") resolve correctly.
