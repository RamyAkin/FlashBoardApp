# FlashBoard — Project Summary

AI-powered flashcard and quiz platform for university exam prep. Built in a 2-day hackathon.

---

## What It Does

Students upload lecture PDFs for a course module. An AI pipeline extracts the content and generates:
- **Flashcards** with spaced repetition (simplified SM-2, deadline-aware)
- **Quizzes** with single/multi-select questions and explanations
- **Module summaries** for a chatbot that can answer questions about the material

Students review flashcards with a 4-button rating system (Again/Hard/Good/Easy). The system schedules reviews based on difficulty and upcoming exam dates. Quizzes have leaderboards for friendly competition.

---

## Architecture

### Tech Stack
| Layer | Technology |
|-------|-----------|
| Backend | NestJS 11, TypeScript, Prisma 6 |
| Database | PostgreSQL 16 (Docker) |
| Frontend | Flutter (iOS, Android, web, macOS) |
| AI Pipeline | Claude Code Agent system (3-tier) |
| Runtime | Bun |

### Backend API (25+ endpoints)
- **Users** — upsert by email, settings management
- **Modules** — CRUD, summary for chatbot context
- **Exams** — CRUD, deadline-aware scheduling per module
- **Lectures / Topics** — hierarchical content organization
- **Cards** — bulk create (AI pipeline), per-module/lecture queries
- **Review Queue** — prioritized daily study queue (LAPSED → overdue → new → upcoming)
- **Review** — submit rating, SM-2 update + review log (transactional)
- **Quizzes** — nested create with questions, per-module listing
- **Chat** — module-scoped chatbot (OpenAI-backed)

### AI Pipeline (Three-Tier Agent System)
```
Orchestrator ──→ Sub-orchestrators (per topic cluster) ──→ Sub-agents (per PDF)
```
- **Sub-agents** read individual PDFs, extract flashcards + quiz candidates
- **Sub-orchestrators** deduplicate, synthesize across lectures, enforce quality
- **Orchestrator** assembles final outputs, persists to API
- All communication via JSON files on disk (context window protection)

### Frontend (Flutter)
- 9 screens: login, dashboard, modules, flashcards, quiz selection, quiz, chat, leaderboard, profile
- Riverpod state management, GoRouter navigation
- HTTP client connecting to backend API

---

## Data Model

```
User
  └── Module
        ├── Exam (date, description)
        ├── Lecture
        │     └── Topic
        │           └── Card (SM-2 state: stability, retrievability, difficulty)
        │                 └── ReviewLog
        ├── Quiz
        │     ├── Question (options[], correctAnswers[], multi-select)
        │     └── Leaderboard
        │           ├── Subscription
        │           └── Score
        └── Pdf (deduplicated via fileHash)
```

---

## Current State

### Complete
- Full backend API with all endpoints
- AI pipeline for AI module (CO3519): 17 lectures → 208 flashcards, 55 quiz questions, 3 quizzes
- Spaced repetition engine with deadline-aware scheduling
- Exam model (per-module deadlines)
- Seed data pipeline (export/import for team sharing)
- Leaderboard seeding (5 users, scores)
- Flutter app structure with screens and services

### In Progress
- Distributed Systems module (CO3404): Layer 3 extraction done, Layer 2 synthesis partially complete
- Frontend API wiring (login and modules connected, flashcard/quiz screens partial)

### Not Implemented
- PDF upload endpoint (PDFs placed manually)
- Leaderboard CRUD API (data exists via seeding)
- Full chatbot integration (endpoint exists, context grounding partial)

---

## Running It

```bash
docker compose up -d                          # PostgreSQL
cd backend && bun install && cp .env.example .env
bunx prisma migrate dev                       # Apply migrations
bun run import-seed.ts                        # Seed AI module data
bun run start:dev                             # http://localhost:3000

cd frontend && flutter run                    # Flutter app
```

---

## Team

| Role | Focus |
|------|-------|
| Backend & Data | NestJS, Prisma, PostgreSQL, spaced repetition, leaderboard, chatbot |
| AI Pipeline (Leander) | PDF parsing, flashcard/quiz generation, 3-tier agent architecture, seed pipeline |
| Frontend | Flutter UI, flashcard/quiz experience, settings, leaderboard view |
