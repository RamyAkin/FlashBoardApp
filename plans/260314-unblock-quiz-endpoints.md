# Unblock Quiz & Module Summary Endpoints

**Goal**: Add missing CRUD endpoints so the AI pipeline output can be fully persisted.

## What's blocked

| Data | File ready | Endpoint needed |
|------|-----------|-----------------|
| 128 quiz questions + 3 quiz variants | `data/output/ai/quizzes.json`, `question_pool.json` | `POST /quizzes` |
| Module summary (chatbot context) | `data/output/ai/summary.md` | `PATCH /modules/:id` |
| ~~PDF registration~~ | — | ~~Not needed for PoC~~ |

## Changes

### 1. Quizzes module (new)

Generate scaffold: `bunx nest g resource quizzes --no-spec`

**QuizzesController** (`src/quizzes/quizzes.controller.ts`):
- `POST /quizzes` — create quiz with nested questions
- `GET /quizzes/module/:moduleId` — list quizzes for a module
- `GET /quizzes/:id` — single quiz with questions

**QuizzesService** (`src/quizzes/quizzes.service.ts`):
```ts
// POST body shape — mirrors quizzes.json structure
interface CreateQuizDto {
  moduleId: string
  name: string
  questions: {
    question: string
    options: string[]
    correctAnswers: number[]  // indices into options
    isMultiSelect: boolean
    explanation?: string
  }[]
}
```

Use `prisma.quiz.create({ data: { ...dto, questions: { create: dto.questions } } })` for nested create.

### 2. Module PATCH (add to existing modules controller)

**ModulesController** — add:
```ts
@Patch(':id')
update(@Param('id') id: string, @Body() body: { name?: string; summary?: string }) {
  return this.modulesService.update(id, body)
}
```

**ModulesService** — add:
```ts
update(id: string, data: { name?: string; summary?: string }) {
  return this.prisma.db.module.update({ where: { id }, data })
}
```

### 3. Wire up

Add `QuizzesModule` to `AppModule.imports`.

## Order of operations

1. Quizzes module (most impactful — unblocks leaderboard flow)
2. Module PATCH (one-liner addition)

## After endpoints land

Run persistence script to POST `quizzes.json` + `summary.md`, then re-export seed:
```bash
bun run export-seed.ts   # regenerate ai_seed.json with quizzes included
```
