# Layer 1: Orchestrator Guide

Reference guide for running the AI pipeline. Not a prompt — this is the playbook
for the main Claude Code session.

## Pre-flight

1. PDFs organized in `./data/pdfs/{module_name}/` (e.g., `distributed_systems/`)
2. Optional: a short text hint about module focus (NOT the full brief PDF — those are
   mostly admin boilerplate). Example: "AI module emphasizes: SVM, KNN, CNNs, transfer
   learning, evaluation metrics. Focus on model selection reasoning." Place as a
   `hint.txt` in the module's PDF directory if desired.
3. Backend running at localhost:3000 (for persistence pass)
4. Docker/PostgreSQL up (`docker compose up -d`)

## Step 1: Scan & Cluster

Read the module hint (if `hint.txt` exists in the PDF directory) and the first page
of each PDF to get lecture titles and high-level topics. Group lectures into 4-6
topic clusters based on thematic overlap.

Create the output directory structure:
```
./data/output/{module_name}/raw/       # Layer 3 writes here
./data/output/{module_name}/topics/    # Layer 2 writes here
```

## Step 2: Spawn Layer 3 Sub-Agents

For each PDF, spawn a sub-agent using the Agent tool:
- Use `run_in_background: true`
- Use the prompt template from `./prompts/layer3-sub-agent.md`
- Fill in `{{pdf_path}}`, `{{output_path}}`, `{{pdf_filename}}`
- Batch ~5 agents at a time to stay within concurrency limits
- Wait for all to complete before proceeding

## Step 3: Spawn Layer 2 Sub-Orchestrators

For each topic cluster, spawn a sub-orchestrator:
- Use `run_in_background: true`
- Use the prompt template from `./prompts/layer2-sub-orchestrator.md`
- Fill in `{{raw_file_paths}}`, `{{output_path}}`, `{{cluster_name}}`, `{{lecture_list}}`
- All clusters can run in parallel

## Step 4: Final Assembly

Read the topic cluster JSONs from `./data/output/{module_name}/topics/`.

Produce:
- `flashcards.json` — all flashcards grouped by topic (direct merge from clusters)
- `question_pool.json` — all quiz questions from all clusters
- `quizzes.json` — 2-3 pre-assembled quiz variants sampled from the pool:
  - "Comprehensive Mix": 25 questions, proportional topic coverage
  - "Quick 15": 15 questions, broad sampling
  - Topic-specific quizzes if pool > 150 questions
- `summary.md` — concatenated summary fragments + brief intro from assignment brief

## Step 5: Persistence

POST to backend API in this order:
1. Create or reuse Module → get moduleId
2. For each lecture: POST /lectures → get lectureId
3. For each topic in lecture: POST /topics → get topicId
4. For each topic's flashcards: POST /cards with { topicId, cards: [{front, back}] }
5. For each quiz variant: POST /quizzes with { moduleId, name, questions: [...] }
6. For each PDF: POST /pdfs/register with { moduleId, filename, fileHash }
7. PATCH or PUT module summary (endpoint TBD)

## Step 6: Seed Export

Dump the full ID-mapped state to `./data/seeds/{module_name}_seed.json` so teammates
can replay the POST sequence against their own local backend.

## Context Budget Reminder

At no point should the orchestrator read raw PDF content or Layer 3 JSON files.
Only read: assignment brief, PDF first pages, sub-agent/sub-orchestrator one-liner
confirmations, and Layer 2 aggregated topic files.
