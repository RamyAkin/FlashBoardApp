# Frontend API Integration Plan

## Goal
Wire Flutter frontend to NestJS backend, replacing all mock data with real API calls.

## Steps

### 1. Backend: Users module + CORS ✅
- `POST /users` (upsert by email), `GET /users/email/:email`, `PATCH /users/:id`
- `app.enableCors({ origin: '*' })` in main.ts

### 2. Flutter: HTTP client + services
- Add `http` package to pubspec.yaml ✅
- `lib/services/api_client.dart` — base URL + shared GET/POST/PATCH helpers
- `lib/services/user_service.dart` — upsert + findByEmail
- `lib/services/module_service.dart` — findAllByUser + findOne
- `lib/services/card_service.dart` — getByModule, getReviewQueue, submitReview
- `lib/services/quiz_service.dart` — getByModule, getOne

### 3. Flutter: Async providers
- `userIdProvider` — stores userId in SharedPreferences
- `modulesProvider(userId)` — FutureProvider, fetches modules list
- `cardsProvider(moduleId)` — FutureProvider, fetches cards for module
- `reviewQueueProvider(userId, moduleId?)` — FutureProvider

### 4. Wire login screen
- On submit: call `UserService.upsert(name, email)` → store userId in SharedPrefs + provider
- Email is derived as `{name.toLowerCase()}@flashboard.local` (no auth needed for hackathon)

### 5. Wire home + modules screens
- Replace `mockModules` with `ref.watch(modulesProvider(userId))`
- Show loading spinner while loading, error text on failure

### 6. Wire flashcard screen
- Replace `mockCards` with `ref.watch(cardsProvider(moduleId))`
- After flip: show rating buttons (Again/Hard/Good/Easy) → `CardService.submitReview`

### 7. Wire quiz screen (if time allows)
- Fetch questions from `QuizService.getByModule(moduleId)`
- Submit score

## Data shape mapping (mock → API)
| Mock field | API source |
|---|---|
| `ModuleItem.id` | `Module.id` |
| `ModuleItem.name` | `Module.name` |
| `ModuleItem.topics` | `GET /lectures/:moduleId` → topics per lecture |
| `ModuleItem.lessons` | `GET /lectures/:moduleId` → lecture names |
| `ModuleItem.totalCards` | count from `GET /cards/module/:moduleId` |
| `ModuleItem.avgScore/recall/lastStudied` | computed from ReviewLogs (not available yet — keep as placeholder) |
| `FlashCardItem` | `Card` (id, front, back) |
