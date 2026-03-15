import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'
import { CardState } from '@prisma/client'

@Injectable()
export class ReviewService {
  constructor(private readonly prisma: PrismaService) {}

  async submitRating(cardId: string, rating: number) {
    if (rating < 1 || rating > 4) throw new BadRequestException('Rating must be 1–4')

    const card = await this.prisma.db.card.findUnique({
      where: { id: cardId },
    })
    if (!card) throw new NotFoundException(`Card ${cardId} not found`)

    const now = new Date()
    const nextExam = await this.prisma.db.exam.findFirst({
      where: { moduleId: card.moduleId, date: { gt: now } },
      orderBy: { date: 'asc' },
    })
    const examDate = nextExam?.date ?? null

    let { stability: s, difficulty } = card
    let newState: CardState
    let newRetrievability: number
    let newLapseCount = card.lapseCount

    // Ensure minimum difficulty modifier for meaningful spacing
    const diffMod = Math.max(0.5, difficulty)

    if (rating === 1) {
      // Again — full reset
      s = 1
      newState = CardState.LAPSED
      newRetrievability = 0
      newLapseCount += 1
    } else if (rating === 2) {
      // Hard — shrink stability
      s = Math.max(1, s * 0.8)
      newState = card.state === CardState.NEW ? CardState.LEARNING : card.state
      newRetrievability = 0.6
    } else if (rating === 3) {
      // Good
      s = s * (1 + 0.2 * diffMod)
      newState = CardState.REVIEW
      newRetrievability = 1
    } else {
      // Easy
      s = s * (1 + 0.3 * diffMod)
      newState = CardState.REVIEW
      newRetrievability = 1
    }

    // Next review date
    let nextReview: Date
    if (rating === 1) {
      nextReview = new Date(now)
      nextReview.setDate(nextReview.getDate() + 1)
    } else {
      nextReview = new Date(now)
      nextReview.setDate(nextReview.getDate() + Math.round(s))
    }

    // Deadline-aware cap — never schedule past the exam, but also never in the past
    if (examDate && nextReview > examDate) {
      const dayBeforeExam = new Date(examDate)
      dayBeforeExam.setDate(dayBeforeExam.getDate() - 1)
      const tomorrow = new Date(now)
      tomorrow.setDate(tomorrow.getDate() + 1)
      nextReview = dayBeforeExam > tomorrow ? dayBeforeExam : tomorrow
    }

    const [updatedCard] = await this.prisma.db.$transaction([
      this.prisma.db.card.update({
        where: { id: cardId },
        data: {
          stability: s,
          retrievability: newRetrievability,
          state: newState,
          nextReview,
          lastReview: now,
          lapseCount: newLapseCount,
        },
      }),
      this.prisma.db.reviewLog.create({
        data: {
          cardId,
          rating,
          retrievability: card.retrievability,
          stability: card.stability,
        },
      }),
    ])

    return updatedCard
  }
}
