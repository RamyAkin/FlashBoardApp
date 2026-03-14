# AI Pipeline: PDF → Flashcards, Quizzes, Chatbot Context

**Status**: Planned
**Owner**: Leander (AI Pipeline)

## Problem

Students upload lecture PDFs (up to 20 per module, 15-25 pages each). We need to extract structured learning content: flashcards per topic, quiz questions per module, and a compressed summary for the chatbot. Naive approaches (dump everything into one LLM call) degrade badly at scale — 20 PDFs × 20 pages = 400+ pages of content will tank output quality as the model enters token-saving mode.

## Architecture: Three-Layer Agent System

Uses Claude Code's Agent tool as the runtime. No custom orchestration code to build.

```
Layer 1: ORCHESTRATOR (main Claude Code session)
  Reads: assignment brief + first page of each PDF (titles/TOCs)
  Does: groups lectures into 4-6 topic clusters
  Spawns: ALL Layer 3 sub-agents in parallel (batched if needed)
  Then spawns: Layer 2 sub-orchestrators in parallel (after sub-agents complete)
  Finally: reads sub-orchestrator outputs, does final assembly + persistence

Layer 2: SUB-ORCHESTRATORS (one per topic cluster, 3-5 lectures each)
  Reads: sub-agent JSON outputs for their assigned cluster
  Does: synthesizes coherent flashcards, generates cross-lecture quiz questions,
        ensures no duplication, tags difficulty
  Outputs: topic_cluster_{name}.json
  Note: does NOT spawn agents — only reads/writes files

Layer 3: SUB-AGENTS (one per PDF)
  Reads: single lecture PDF (15-25 pages, including images)
  Does: extracts key concepts, generates flashcard candidates, identifies
        quiz-worthy content, extracts key terms for summary
  Outputs: lecture_{name}_raw.json
```

**Important**: Claude Code agents cannot spawn sub-agents (no recursive Agent calls).
The orchestrator is the sole spawner — it runs Layer 3 first, waits, then runs Layer 2.

### Image-heavy slides

Some PDFs (especially Software Modeling with UML) are diagram-heavy. Claude Code's
Read tool can read PDFs and see images natively. Sub-agent prompts must explicitly
instruct: "describe diagrams, extract relationships from UML, don't skip visual content."
For formula-heavy AI slides: "transcribe formulas, explain notation, create flashcards
that test understanding of the formula's components."

### Why three layers, not two

The aggregation step itself is heavy. If one "aggregator" ingests 20 lecture JSONs (~100-200 pages of structured output), quality degrades. Sub-orchestrators handling 3-5 lectures each keeps the context focused and the output coherent. Each layer only sees structured summaries from below, never raw PDF content from two levels down.

### Data flow

```
PDFs in ./data/pdfs/{module_name}/
  ↓
Sub-agents write → ./data/output/{module_name}/raw/lecture_{name}.json
  ↓
Sub-orchestrators read raw, write → ./data/output/{module_name}/topics/topic_{name}.json
  ↓
Orchestrator reads topics, writes:
  → ./data/output/{module_name}/flashcards.json    (all flashcards, grouped by topic)
  → ./data/output/{module_name}/quizzes.json       (2-3 pre-assembled quiz variants)
  → ./data/output/{module_name}/question_pool.json (full 100-200 question pool)
  → ./data/output/{module_name}/summary.md         (executive summary for chatbot)
  ↓
Persistence pass: POST to backend API
  → ./data/seeds/{module_name}_seed.json           (portable fixture for team sharing)
```

## Sub-Agent Output Format (Layer 3)

Each sub-agent processes one PDF and outputs:

```json
{
  "lectureName": "Lecture 5: Distributed Consensus",
  "topics": [
    {
      "name": "Raft Consensus Algorithm",
      "flashcards": [
        { "front": "...", "back": "..." }
      ],
      "quizCandidates": [
        {
          "question": "...",
          "options": ["A", "B", "C", "D"],
          "correctAnswers": [0, 2],
          "isMultiSelect": true,
          "explanation": "A and C because..."
        }
      ],
      "keyConcepts": ["leader election", "log replication", "safety guarantee"]
    }
  ]
}
```

## Sub-Orchestrator Output Format (Layer 2)

Aggregates 3-5 lecture outputs into coherent topic cluster:

```json
{
  "clusterName": "Consensus & Fault Tolerance",
  "lectures": ["Lecture 5", "Lecture 6", "Lecture 8"],
  "flashcards": [
    {
      "topicName": "Raft Consensus Algorithm",
      "lectureName": "Lecture 5: Distributed Consensus",
      "cards": [{ "front": "...", "back": "..." }]
    }
  ],
  "quizQuestions": [
    {
      "question": "...",
      "options": ["A", "B", "C", "D"],
      "correctAnswers": [0],
      "isMultiSelect": false,
      "explanation": "...",
      "sourceLecture": "Lecture 5"
    }
  ],
  "summaryFragment": "Markdown summary of this topic cluster..."
}
```

## Quiz Strategy: Option B (Question Pool + Fixed Quizzes)

- Sub-agents generate 5-10 quiz candidates per lecture (where sufficient testable content exists)
- Sub-orchestrators refine and deduplicate → ~15-30 quality questions per cluster
- Orchestrator assembles full pool (100-200 per module)
- Pre-builds 2-3 quiz variants by sampling:
  - "Comprehensive Mix" — 25 questions, proportional topic coverage
  - "Quick 15" — 15 questions, broad coverage
  - Topic-specific quizzes if pool is large enough
- ~70% single-select, ~30% multi-select
- Each Quiz is frozen (write-once). Leaderboard fairness: everyone gets same questions.

## Schema Changes (already applied to schema.prisma)

```prisma
// Question: correctAnswer String → correctAnswers Int[] + isMultiSelect + explanation
model Question {
  correctAnswers Int[]           // indices into options array
  isMultiSelect  Boolean @default(false)
  explanation    String?         // why the answer is correct
}

// Module: added summary field for chatbot context
model Module {
  summary String?               // pre-compressed markdown for chatbot
}
```

Migration pending: `cd backend && bun install && bunx prisma migrate dev --name question_multiselect_module_summary`

## Persistence: API Calls + Seed Fixture

### POST sequence (after all files generated)

1. `POST /pdfs/check-cache` — skip if already processed (fileHash dedup)
2. `POST /modules` or use existing module ID
3. For each lecture: `POST /lectures` → for each topic: `POST /topics`
4. For each topic's flashcards: `POST /cards` (bulk: `{ topicId, cards: [{front, back}] }`)
5. For each quiz variant: `POST /quizzes` with questions
6. `POST /pdfs/register` — mark PDF as processed
7. Update module summary (endpoint TBD with backend)

### Seed fixture for team sharing

After POSTing, dump the full generated state to `./data/seeds/{module_name}_seed.json`. Teammates can load this via a seed script that replays the POST sequence against their local backend. No pg_dump needed — portable and readable.

## Execution Plan

### Step 1: Prepare inputs
- Organize PDFs into `./data/pdfs/{module_name}/`
- Place assignment brief in `./data/briefs/`

### Step 2: Build prompt templates
- Sub-agent prompt (per-PDF extraction)
- Sub-orchestrator prompt (cross-lecture synthesis)
- Create in `./prompts/` for reuse across modules

### Step 3: Run pipeline (per module)
- Orchestrator reads brief + PDF first pages
- Groups into clusters, spawns sub-orchestrators
- Sub-orchestrators spawn sub-agents (parallel within cluster)
- Aggregation passes produce final outputs
- Persistence pass POSTs to API

### Step 4: Verify + seed
- Spot-check flashcard quality and quiz question plausibility
- Generate seed fixture
- Share with team

## Courses

| Course | Content Style | Expected Complexity |
|--------|--------------|-------------------|
| Advanced Software Modeling | Images + text (UML, architecture diagrams) | High — diagrams carry meaning |
| AI | Images + text (math, model architectures) | High — formulas need careful extraction |
| Distributed Systems | Mostly text | Medium — more straightforward extraction |

## Out of Scope

- Frontend (separate teammate)
- Spaced repetition algorithm (already implemented in backend)
- Leaderboard logic (already implemented in backend)
- PDF upload endpoint (backend concern)
- Full idempotency / error recovery (PoC, running 1-3 times max)
