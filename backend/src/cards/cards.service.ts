import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'

interface CreateCardDto {
  front: string
  back: string
}

@Injectable()
export class CardsService {
  constructor(private readonly prisma: PrismaService) {}

  async createMany(topicId: string, cards: CreateCardDto[]) {
    const topic = await this.prisma.db.topic.findUnique({
      where: { id: topicId },
      include: { lecture: true },
    })
    if (!topic) throw new NotFoundException(`Topic ${topicId} not found`)

    return this.prisma.db.card.createManyAndReturn({
      data: cards.map((c) => ({
        topicId,
        lectureId: topic.lectureId,
        moduleId: topic.lecture.moduleId,
        front: c.front,
        back: c.back,
      })),
    })
  }

  findAllByModule(moduleId: string) {
    return this.prisma.db.card.findMany({
      where: { moduleId },
      orderBy: { createdAt: 'asc' },
    })
  }

  findAllByLecture(lectureId: string) {
    return this.prisma.db.card.findMany({
      where: { lectureId },
      orderBy: { createdAt: 'asc' },
    })
  }
}
