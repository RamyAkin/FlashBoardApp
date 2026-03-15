# FlashBoard — Executive Summary

**For team alignment. Read this first.**

---

## What's Actually Working Right Now

| Component | Status | Details |
|-----------|--------|---------|
| Backend API | **Live** | 25+ endpoints, all functional on `localhost:3000` |
| Database | **Live** | PostgreSQL 16 via Docker, migrations applied |
| AI Module (CO3519) | **Seeded** | 208 flashcards, 55 quiz questions, 3 quizzes, 17 lectures, 63 topics |
| Spaced Repetition | **Working** | Full SM-2 engine with deadline-aware scheduling |
| Exam Model | **Working** | Per-module exam dates, replaces old User.examDate |
| Leaderboard | **Seeded** | 5 users with scores, demo user in 3rd place |
| DS Module (CO3404) | **Partial** | PDFs extracted, synthesis in progress, not yet in DB |
| Frontend | **Scaffolded** | 9 screens exist, partially wired to API |
| Chatbot | **Endpoint exists** | Needs `OPENAI_API_KEY` in `.env` to function |

---

## API Endpoints (What Frontend Can Call)

```
POST   /users                        — Upsert user by email
GET    /users/email/:email           — Find user (login)
PATCH  /users/:id                    — Update settings

GET    /modules/user/:userId         — List modules
GET    /modules/:id                  — Module detail
PATCH  /modules/:id                  — Update name/summary

POST   /exams                        — Create exam { moduleId, date, description? }
GET    /exams/module/:moduleId       — List exams for module
PATCH  /exams/:id                    — Update exam
DELETE /exams/:id                    — Delete exam

GET    /lectures/:moduleId           — Lectures with topic/card counts

GET    /cards/module/:moduleId       — All cards for module
GET    /cards/lecture/:lectureId     — Cards for lecture

GET    /review-queue/:userId         — Today's study queue (all modules)
GET    /review-queue/:userId/module/:moduleId — Queue for one module
POST   /review                       — Submit rating { cardId, rating: 1-4 }

GET    /quizzes/module/:moduleId     — List quizzes
GET    /quizzes/:id                  — Quiz with questions

POST   /chat                         — { moduleId, message }
```

---

## Data Shape Cheat Sheet

**User**: `{ id, name, email, dailyCardLimit, leaderboardOpt }`
- No more `examDate` on User — it's on Exam now

**Module**: `{ id, userId, name, summary? }`

**Exam**: `{ id, moduleId, date, description? }`
- Multiple per module. Review engine auto-uses the nearest upcoming one.

**Card**: `{ id, front, back, state: NEW|LEARNING|REVIEW|LAPSED, nextReview, ... }`
- Rating 1-4 maps to Again/Hard/Good/Easy

**Quiz**: `{ id, moduleId, name, questions[] }`
- Questions have `options[]`, `correctAnswers[]` (indices), `isMultiSelect`, `explanation?`

**Leaderboard**: `{ id, quizId, creatorId, name }` → subscriptions + scores

---

## Boundaries & Constraints

- **No auth** — any caller can act as any user by passing userId. Hackathon scope.
- **No file upload** — PDFs are placed manually in `data/pdfs/{module}/`
- **No leaderboard CRUD API** — data exists via seeding only. Frontend should display, not create.
- **Chatbot needs `OPENAI_API_KEY`** — add to `backend/.env` for it to work
- **Quiz questions are write-once** — AI generates them, they don't change (leaderboard fairness)
- **Review queue requires userId** — always scoped to the authenticated user's cards

---

## Seed Data (What's in the DB)

Run `bun run import-seed.ts` from `backend/` to populate:

| Entity | Count |
|--------|-------|
| Users | 5 (1 demo + 4 fake for leaderboard) |
| Modules | 1 (AI CO3519) |
| Exams | 1 (June 20, 2026) |
| Lectures | 17 |
| Topics | 63 |
| Cards | 217 (all state: NEW) |
| Quizzes | 3 (AI Comprehensive, Quick Review, Deep Learning Focus) |
| Questions | 55 |
| Leaderboard | 1 with 5 subscriptions, 5 scores |

**Demo user**: `demo@flashboard.ai` (ID: `3a249fe3-7aac-4d0d-b2b7-6bbe1238adfd`)

---

## Quick Start

```bash
docker compose up -d
cd backend && bun install && cp .env.example .env
bunx prisma migrate dev
bun run import-seed.ts
bun run start:dev               # http://localhost:3000
```
