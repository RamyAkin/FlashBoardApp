import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'

@Injectable()
export class TopicsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(lectureId: string, name: string) {
    const lecture = await this.prisma.db.lecture.findUnique({ where: { id: lectureId } })
    if (!lecture) throw new NotFoundException(`Lecture ${lectureId} not found`)
    return this.prisma.db.topic.create({
      data: { lectureId, name },
    })
  }
}
