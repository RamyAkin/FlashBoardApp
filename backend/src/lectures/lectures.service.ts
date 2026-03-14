import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'

@Injectable()
export class LecturesService {
  constructor(private readonly prisma: PrismaService) {}

  async create(moduleId: string, name: string) {
    const module = await this.prisma.db.module.findUnique({ where: { id: moduleId } })
    if (!module) throw new NotFoundException(`Module ${moduleId} not found`)
    return this.prisma.db.lecture.create({
      data: { moduleId, name },
    })
  }

  findAllByModule(moduleId: string) {
    return this.prisma.db.lecture.findMany({
      where: { moduleId },
      orderBy: { createdAt: 'asc' },
      include: {
        _count: { select: { topics: true, cards: true } },
      },
    })
  }
}
