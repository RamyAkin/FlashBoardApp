import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'
import { Card, CardState } from '@prisma/client'

@Injectable()
export class ReviewQueueService {
  constructor(private readonly prisma: PrismaService) {}

  async getQueue(userId: string, moduleId?: string): Promise<Card[]> {
    const user = await this.prisma.db.user.findUnique({ where: { id: userId } })
    if (!user) throw new NotFoundException(`User ${userId} not found`)

    const now = new Date()
    const twoDaysFromNow = new Date(now.getTime() + 2 * 24 * 60 * 60 * 1000)
    const baseWhere = { moduleId: moduleId ?? undefined, module: { userId } }

    // 1. LAPSED cards
    const lapsed = await this.prisma.db.card.findMany({
      where: { ...baseWhere, state: CardState.LAPSED },
      orderBy: { retrievability: 'asc' },
    })

    // 2. Overdue cards (REVIEW or LEARNING, nextReview in the past)
    const overdue = await this.prisma.db.card.findMany({
      where: {
        ...baseWhere,
        state: { in: [CardState.REVIEW, CardState.LEARNING] },
        nextReview: { lte: now },
      },
      orderBy: { retrievability: 'asc' },
    })

    // 3. New cards — up to daily budget
    let nextExamDate: Date | null = null
    if (moduleId) {
      const nextExam = await this.prisma.db.exam.findFirst({
        where: { moduleId, date: { gt: now } },
        orderBy: { date: 'asc' },
      })
      nextExamDate = nextExam?.date ?? null
    }
    const newCardLimit = this.calcDailyNewLimit(user.dailyCardLimit, nextExamDate)
    const newCards = await this.prisma.db.card.findMany({
      where: { ...baseWhere, state: CardState.NEW },
      orderBy: { createdAt: 'asc' },
      take: newCardLimit,
    })

    // 4. Upcoming cards (due within 2 days, not already overdue)
    const upcoming = await this.prisma.db.card.findMany({
      where: {
        ...baseWhere,
        state: { in: [CardState.REVIEW, CardState.LEARNING] },
        nextReview: { gt: now, lte: twoDaysFromNow },
      },
      orderBy: { nextReview: 'asc' },
    })

    return [...lapsed, ...overdue, ...newCards, ...upcoming]
  }

  private calcDailyNewLimit(dailyCardLimit: number, examDate: Date | null): number {
    if (!examDate) return dailyCardLimit
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    const exam = new Date(examDate)
    exam.setHours(0, 0, 0, 0)
    const availableDays = Math.max(1, Math.ceil((exam.getTime() - today.getTime()) / (1000 * 60 * 60 * 24)))
    return Math.ceil(dailyCardLimit / availableDays)
  }
}
