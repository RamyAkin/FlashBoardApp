# Exam Model + Leaderboard Seeding

## Goal
Replace `User.examDate` with a proper `Exam` model associated with `Module`. Seed leaderboard with plausible users.

## Schema Change

```prisma
model Exam {
  id          String   @id @default(uuid())
  moduleId    String
  date        DateTime
  description String?
  module      Module   @relation(fields: [moduleId], references: [id])
  createdAt   DateTime @default(now())
}
```

- `Module` gets `exams Exam[]` relation
- Drop `User.examDate` column

## Review Engine Update

Both `ReviewService` and `ReviewQueueService` currently resolve exam date via `card.module.user.examDate`.

New resolution: find nearest upcoming exam via Prisma:
```ts
prisma.db.exam.findFirst({
  where: { moduleId, date: { gt: new Date() } },
  orderBy: { date: 'asc' },
})
```

If no upcoming exam exists → no deadline (same as current `examDate: null` behavior).

## Files to Create/Modify

1. **`backend/prisma/schema.prisma`** — Add `Exam` model, add `exams` to `Module`, remove `examDate` from `User`
2. **`backend/prisma/migrations/xxx_add_exam_model/`** — Generated migration
3. **`backend/src/exams/exams.module.ts`** — NestJS module
4. **`backend/src/exams/exams.service.ts`** — CRUD + `getNextExamDate(moduleId)`
5. **`backend/src/exams/exams.controller.ts`** — REST endpoints
6. **`backend/src/review/review.service.ts`** — Use exam date from module's exams
7. **`backend/src/review-queue/review-queue.service.ts`** — Use exam date from module's exams
8. **`backend/src/app.module.ts`** — Register ExamsModule
9. **`backend/import-seed.ts`** — Add exam + leaderboard seeding
10. **`data/seeds/ai_seed.json`** — Add exams, fake users, leaderboard data

## API Endpoints

```
POST   /exams          — { moduleId, date, description? }
GET    /exams/module/:moduleId — all exams for a module
PATCH  /exams/:id       — { date?, description? }
DELETE /exams/:id
```

## Leaderboard Seed

- Create 4 fake users (study buddies)
- Create a Leaderboard for "AI Comprehensive" quiz
- Subscribe all 5 users (demo + 4 fake)
- Scores: demo user in 3rd place
