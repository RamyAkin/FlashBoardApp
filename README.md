# FlashBoard

AI-powered flashcard & quiz platform for university exam prep. Converts lecture PDFs into spaced-repetition flashcards, quizzes with leaderboards, and a chatbot context summary.

## Prerequisites

- [Bun](https://bun.sh)
- [OrbStack](https://orbstack.dev) or Docker Desktop

## Quick start

```bash
# 1. Start PostgreSQL
docker compose up -d

# 2. Set up backend
cd backend
bun install
cp .env.example .env
bunx prisma migrate dev

# 3. Seed the database
bun run import-seed.ts

# 4. Start the dev server
bun run start:dev    # http://localhost:3000
```

## Seeding

All AI-generated content (flashcards, quizzes, module summaries) is committed as `data/seeds/ai_seed.json`. Running `import-seed.ts` loads it into your local DB — no need to run the AI pipeline yourself.

**What's in the seed:**
- 1 user (`demo@flashboard.ai`)
- 1 module (Artificial Intelligence CO3519) with chatbot summary
- 17 lectures, 63 topics, 217 flashcards
- 3 quizzes, 55 questions (multi-select, explanations)

**Re-export after DB changes:**
```bash
cd backend && bun run export-seed.ts
```

## Project structure

```
flashboard/
├── backend/          # NestJS 11 + Prisma 6 API (see backend/README.md)
├── data/
│   ├── seeds/        # Committed seed fixtures
│   ├── pdfs/         # Lecture PDFs (gitignored)
│   └── output/       # AI pipeline output (gitignored)
├── prompts/          # AI pipeline prompt templates
├── plans/            # Implementation plans
└── docker-compose.yml
```

## Tech stack

- **Backend**: NestJS 11, Prisma 6, PostgreSQL 16
- **AI Pipeline**: Claude Code agents (3-layer architecture)
- **Package manager**: Bun
