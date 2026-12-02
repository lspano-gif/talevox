-- Talevox — draft schema for the "Series Bible" voice-consistency system
-- Target: Postgres (Supabase). See docs/specs/voice-consistency.md
-- Status: DRAFT. Not yet applied anywhere.

create extension if not exists vector;     -- pgvector, for speaker embeddings
create extension if not exists pgcrypto;   -- gen_random_uuid()

create table series (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null,                       -- auth.users.id
  title       text not null,
  visibility  text not null default 'private'      -- private | community
              check (visibility in ('private','community')),
  created_at  timestamptz not null default now()
);

create table books (
  id               uuid primary key default gen_random_uuid(),
  series_id        uuid not null references series(id) on delete cascade,
  title            text not null,
  order_in_series  int  not null default 1,
  source_hash      text not null,                  -- dedupe identical uploads
  rights_tier      text not null                   -- private_owned | public_domain | cc | author_licensed
                   check (rights_tier in ('private_owned','public_domain','cc','author_licensed')),
  created_at       timestamptz not null default now()
);

create table chapters (
  id       uuid primary key default gen_random_uuid(),
  book_id  uuid not null references books(id) on delete cascade,
  idx      int  not null,
  title    text,
  status   text not null default 'pending',        -- pending | annotated | rendering | rendered | failed
  unique (book_id, idx)
);

create table characters (
  id               uuid primary key default gen_random_uuid(),
  series_id        uuid not null references series(id) on delete cascade,
  canonical_name   text not null,
  role_tier        text not null
                   check (role_tier in ('narrator','major','recurring','minor','extra')),
  profile          jsonb not null default '{}',     -- age, gender presentation, accent, personality, quirks, species
  voice_brief      text,                            -- natural-language voice description
  fx_preset        text,                            -- system_ai | radio | telepathy | monster | phone | null
  pronunciations   jsonb not null default '{}',
  status           text not null default 'active'
                   check (status in ('active','merged','retired')),
  merged_into      uuid references characters(id),
  first_chapter_id uuid references chapters(id),
  line_count       int not null default 0,
  created_at       timestamptz not null default now()
);

create table character_aliases (
  id            uuid primary key default gen_random_uuid(),
  series_id     uuid not null references series(id) on delete cascade,
  character_id  uuid not null references characters(id) on delete cascade,
  alias         text not null,
  source        text not null default 'llm'         -- llm | user
);
create unique index character_aliases_unique on character_aliases (series_id, lower(alias));

create table voices (
  id                 uuid primary key default gen_random_uuid(),
  provider           text not null,                 -- gemini | elevenlabs | qwen3-tts | byo-elevenlabs
  provider_voice_id  text not null,
  tier               text not null check (tier in ('free','premium','byo')),
  owner_id           uuid,                          -- set for BYO voices only
  license            text,
  consent_record_id  uuid,                          -- required for cloned voices
  attributes         jsonb not null default '{}'
);

create table voice_locks (
  id                   uuid primary key default gen_random_uuid(),
  character_id         uuid not null references characters(id) on delete cascade,
  voice_id             uuid not null references voices(id),
  model_version        text not null,               -- pinned, never 'latest'
  settings             jsonb not null default '{}',
  reference_clip_url   text,
  reference_text       text,
  reference_embedding  vector(192),                 -- ECAPA embedding size; adjust to chosen model
  seed                 int,
  locked_at            timestamptz not null default now(),
  locked_by            text not null default 'auto' check (locked_by in ('auto','user')),
  superseded_by        uuid references voice_locks(id)
);
-- one active lock per character
create unique index voice_locks_active on voice_locks (character_id) where superseded_by is null;

create table lines (
  id            uuid primary key default gen_random_uuid(),
  chapter_id    uuid not null references chapters(id) on delete cascade,
  line_no       int  not null,
  type          text not null check (type in ('dialogue','narration','thought','system')),
  text          text not null,                      -- verbatim source text
  character_id  uuid references characters(id),
  confidence    real,
  direction     jsonb not null default '{}',        -- emotion, intensity, pace, volume
  fx            text,
  cue           text,                               -- scene_break | chapter_open | signature_sfx:<tag>
  needs_review  boolean not null default false,
  unique (chapter_id, line_no)
);

create table line_renders (
  id             uuid primary key default gen_random_uuid(),
  line_id        uuid not null references lines(id) on delete cascade,
  voice_lock_id  uuid not null references voice_locks(id),
  audio_url      text not null,
  duration_ms    int,
  similarity     real,                              -- cosine vs. reference_embedding
  attempt        int not null default 1,
  passed         boolean not null default false,
  created_at     timestamptz not null default now()
);
