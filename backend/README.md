# FlashBoard Backend

NestJS 11 + Prisma 6 + PostgreSQL 16. See the [top-level README](../README.md) for setup & seeding.

## API

### Modules
| Method | Path | Body |
|--------|------|------|
| `POST` | `/modules` | `{ userId, name }` |
| `GET` | `/modules/user/:userId` | — |
| `GET` | `/modules/:id` | — |
| `PATCH` | `/modules/:id` | `{ name?, summary? }` |

### Lectures
| Method | Path | Body |
|--------|------|------|
| `POST` | `/lectures` | `{ moduleId, name }` |
| `GET` | `/lectures/:moduleId` | — |

### Topics
| Method | Path | Body |
|--------|------|------|
| `POST` | `/topics` | `{ lectureId, name }` |

### Cards
| Method | Path | Body |
|--------|------|------|
| `POST` | `/cards` | `{ topicId, cards: [{ front, back }] }` |
| `GET` | `/cards/module/:moduleId` | — |
| `GET` | `/cards/lecture/:lectureId` | — |

### Quizzes
| Method | Path | Body |
|--------|------|------|
| `POST` | `/quizzes` | `{ moduleId, name, questions: [{ question, options, correctAnswers, isMultiSelect, explanation? }] }` |
| `GET` | `/quizzes/module/:moduleId` | — |
| `GET` | `/quizzes/:id` | — |

### Review
| Method | Path | Body |
|--------|------|------|
| `POST` | `/review` | `{ cardId, rating }` (1-4) |
| `GET` | `/review-queue/:userId` | — |
| `GET` | `/review-queue/:userId/module/:moduleId` | — |
