# Leander's Implementation — AI Pipeline & Backend Contributions

## Scope

PDF parsing, flashcard/quiz generation via three-tier agent architecture, chatbot context compression, backend schema design, spaced repetition engine, exam model, seed data pipeline.

---

## Three-Tier Agent Architecture

The AI pipeline uses Claude Code's Agent tool to extract exam-relevant content from lecture PDFs and generate flashcards + quiz questions at scale. The architecture is designed around **context window protection** — no single agent ever sees the full corpus.

```
Layer 1: ORCHESTRATOR (main Claude Code session)
  ├── Reads: assignment brief + PDF first pages (TOCs only)
  ├── Groups lectures into 4–6 topic clusters
  ├── Spawns: Layer 3 sub-agents (all in parallel, background, batched ~5)
  ├── Spawns: Layer 2 sub-orchestrators (parallel, after Layer 3 completes)
  └── Final assembly: merges cluster outputs → 4 canonical files → POST to API

Layer 2: SUB-ORCHESTRATORS (one per topic cluster, 3–5 lectures)
  ├── Reads: Layer 3 raw JSON outputs for assigned cluster
  ├── Deduplicates, synthesizes, applies quality pass
  ├── Generates cross-lecture quiz questions
  └── Outputs: cluster_{name}.json → data/output/{module}/topics/

Layer 3: SUB-AGENTS (one per PDF, 15–25 pages)
  ├── Reads: single lecture PDF (with images)
  ├── Extracts 5–15 flashcards per topic, 5–10 quiz questions per lecture
  └── Outputs: lecture_{name}.json → data/output/{module}/raw/
```

### Context Protection Strategy

- **File-only communication**: agents write JSON to disk, respond with a one-liner ("Done: wrote N flashcards to {filepath}")
- **Background execution**: `run_in_background: true` prevents output transcript from polluting parent context
- **Layered reads**: orchestrator only reads Layer 2 aggregated files, never Layer 3 raw extractions
- **Orchestrator budget**: ~50 pages of actual content (PDFs consumed as TOC-only)

### Quality Rules

**Flashcards:**
- >=60% must target Apply/Analyze/Evaluate (Bloom's taxonomy)
- Banned: "Who invented X?", "What is X?", list recall, milestone trivia
- Preferred: "Why does X differ from Y?", "Given scenario, which approach?"
- One concept per card; self-contained backs

**Quiz Questions:**
- 4 options, plausible wrong answers (common misconceptions, related concepts)
- ~70% single-select, ~30% multi-select
- ~55 questions per module across 3 quiz variants
- Scenario-based preferred over definitional

---

## Pipeline Output

### AI Module (CO3519) — Complete
- 17 lectures processed (18 PDFs, one was a duplicate)
- 5 topic clusters synthesized
- 63 topics, 208 flashcards, 55 quiz questions across 3 quizzes
- Module summary generated for chatbot grounding
- All data seeded to database via `import-seed.ts`

### Distributed Systems Module (CO3404) — In Progress
- 12 lectures, Layer 3 extraction complete (12 raw JSONs)
- Layer 2 synthesis: 3 of 5 clusters done
- API persistence pending

### Output File Structure
```
data/output/{module}/
├── raw/           # Layer 3: one JSON per lecture
├── topics/        # Layer 2: one JSON per cluster
├── flashcards.json    # Final merged flashcards
├── question_pool.json # Full question pool
├── quizzes.json       # 3 quiz variants with selected questions
└── summary.md         # Chatbot context (compressed markdown)
```

---

## Backend Contributions

### Schema Design (Prisma)
- Designed full data model: User, Module, Exam, Pdf, Lecture, Topic, Card, ReviewLog, Quiz, Question, Leaderboard system
- Cards store `moduleId + lectureId` directly to avoid joins for review queues
- PDF dedup via unique `fileHash`
- Write-once questions (frozen for leaderboard fairness)

### Exam Model (replaced User.examDate)
- `Exam { id, moduleId, date, description }` — multiple exams per module
- Review engine uses the next upcoming exam for deadline-aware scheduling
- If no exam exists: no deadline, full daily card budget

### Spaced Repetition Engine
- Simplified SM-2 with stability, retrievability, difficulty
- Review queue priority: LAPSED → overdue → new (budget-limited) → upcoming (2-day window)
- Daily new card budget scales with exam proximity: `dailyCardLimit / daysUntilExam`
- Deadline cap on nextReview: never schedules past exam, never pushes into the past

### Seed Pipeline
- `export-seed.ts`: dumps current DB state to portable JSON fixture
- `import-seed.ts`: replays fixture into fresh database (team sharing)
- Leaderboard seeded with 5 users, demo student in 3rd place

### API Endpoints Implemented
- `POST /cards` — bulk create (AI pipeline target)
- `POST /quizzes` — nested create with questions
- `PATCH /modules/:id` — update summary for chatbot
- `POST/GET/PATCH/DELETE /exams` — full CRUD

---

## Prompt Templates

Stored in `prompts/`, these are injected into agent spawns:

1. **`layer1-orchestrator-guide.md`** — Playbook for the orchestrator session (not an agent prompt itself)
2. **`layer2-sub-orchestrator.md`** — Dedup, synthesize, quality pass, output cluster JSON
3. **`layer3-sub-agent.md`** — Read PDF, extract flashcards + quiz candidates, output lecture JSON
