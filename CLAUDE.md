# FlashBoard

Hackathon project (presentation in ~23h). AI-powered flashcard + quiz platform for university exam prep.

## Team Split

- **Backend & Data** — NestJS, Prisma, PostgreSQL, spaced repetition, leaderboard, chatbot endpoint
- **AI Pipeline (Leander)** — PDF parsing, flashcard/quiz generation, chatbot context compression
- **Frontend** — UI, flashcard/quiz experience, settings, leaderboard view

## Tech Stack

- NestJS 11, TypeScript, Prisma 6, PostgreSQL 16 (via Docker Compose)
- Bun (package manager & runtime — NOT npm/npx, use bun/bunx)
- Backend runs on `localhost:3000`

## Quick Start

```bash
docker compose up -d
cd backend && bun install && cp .env.example .env
bunx prisma migrate dev
bun run import-seed.ts          # load AI-generated seed data
bun run start:dev               # http://localhost:3000
bunx prisma studio              # DB GUI on :5555 (optional)
```

PostgreSQL credentials: `flashboard` / `flashboard` / `flashboard` (user/pass/db), port 5432.

## Schema (Prisma — source of truth: backend/prisma/schema.prisma)

```
User
  id, name, email (unique), dailyCardLimit, leaderboardOpt

Module (belongs to User)
  id, userId, name, summary?

Exam (belongs to Module)
  id, moduleId, date, description?

Pdf (belongs to Module)
  id, moduleId, filename, fileHash (unique — dedup key)

Lecture (belongs to Module)
  id, moduleId, name

Topic (belongs to Lecture)
  id, lectureId, name

Card (belongs to Module + Lecture + Topic)
  id, moduleId, lectureId, topicId, front, back
  stability, retrievability, difficulty, state (NEW|LEARNING|REVIEW|LAPSED)
  nextReview, lastReview, lapseCount

ReviewLog (belongs to Card)
  id, cardId, rating, retrievability, stability

Quiz (belongs to Module)
  id, moduleId, name

Question (belongs to Quiz)
  id, quizId, question, options (String[]), correctAnswers (Int[]), isMultiSelect, explanation?

Leaderboard (belongs to Quiz, created by User)
  id, quizId, creatorId, name
  -> LeaderboardSubscription (userId + leaderboardId, unique pair)
  -> LeaderboardScore (userId, leaderboardId, score)
```

Key: Cards store `moduleId` + `lectureId` directly to avoid joins for review queues.

## AI Pipeline Architecture

Three-layer agent system using Claude Code's Agent tool:

1. **Orchestrator** — reads assignment brief + PDF TOCs, groups lectures into topic clusters, spawns sub-orchestrators
2. **Sub-orchestrators** (per topic cluster, 3-5 lectures) — spawn sub-agents per PDF, aggregate into coherent flashcards + quiz questions
3. **Sub-agents** (per PDF, 15-25 pages) — read individual lecture PDF, extract content, generate candidates

Output lands in `./data/output/` as JSON, then POSTed to backend API.

### AI Pipeline API Targets

```
POST /cards          — bulk create: { topicId, cards: [{front, back}] }
POST /quizzes        — create quiz + nested questions
PATCH /modules/:id   — update module summary for chatbot context
POST /exams          — { moduleId, date, description? }
GET  /exams/module/:moduleId — list exams for a module
PATCH /exams/:id     — update exam date/description
DELETE /exams/:id    — remove an exam
```

### AI Pipeline Rules

- Sub-agents get focused, specific prompts — never dump full module context into one agent
- Parallelize sub-agents aggressively to protect orchestrator context window
- JSON files first, API persistence second — debug by inspecting files
- ~55 quiz questions per module across 3 quiz variants (~70% single-select, ~30% multi-select)
- Flashcards focus on exam-relevant content and lecture-specific details
- Max 20 PDFs per course module, 15-25 pages each
- Three courses: Advanced Software Modeling, AI, Distributed Systems

## File Structure

```
flashboard/
├── backend/               # NestJS app + Prisma
├── data/
│   ├── pdfs/              # Input: lecture PDFs by module
│   ├── briefs/            # Input: assignment briefs
│   ├── output/            # Generated: JSON per lecture/topic
│   └── seeds/             # Generated: seed fixtures for team sharing
├── plans/                 # Implementation plans (required for multi-file changes)
├── prompts/               # Reusable prompt templates for agents
└── docker-compose.yml     # PostgreSQL 16
```

## Design Decisions

- **PDF dedup**: `Pdf.fileHash` (unique) — same PDF uploaded by different students only generates cards once
- **Write-once questions**: AI pipeline posts Questions once, never regenerated
- **Chatbot context**: reads pre-compressed markdown summary per Module, not raw PDFs
- **Spaced repetition**: simplified SM-2, deadline-aware (uses next upcoming `Exam.date` per module)
- **Leaderboard**: scoped to a specific Quiz, not global

## Working Conventions

- **Hackathon PoC** — pragmatism over perfection, but keep code readable
- **Plans first**: multi-file changes need a plan in `./plans/{YYMMDD}-{description}.md`
- **Check before building**: look for existing utilities/patterns before writing new code
- **Types everywhere**: proper TypeScript typing, no `any` unless truly unavoidable
- **Error handling**: fail fast, propagate up — no silent swallowing
- **Comments**: only explain WHY for non-obvious logic, never restate what code does
- **Logging**: minimal — don't log obvious operations
- **Backend API is source of truth** for data shapes — always check the Prisma schema
- **Challenge, don't serve**: point out bad ideas, ask when requirements are unclear
