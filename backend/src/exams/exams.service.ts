import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'

@Injectable()
export class ExamsService {
  constructor(private readonly prisma: PrismaService) {}

  create(moduleId: string, date: string, description?: string) {
    return this.prisma.db.exam.create({
      data: { moduleId, date: new Date(date), description },
    })
  }

  findAllByModule(moduleId: string) {
    return this.prisma.db.exam.findMany({
      where: { moduleId },
      orderBy: { date: 'asc' },
    })
  }

  async update(id: string, data: { date?: string; description?: string }) {
    const exam = await this.prisma.db.exam.findUnique({ where: { id } })
    if (!exam) throw new NotFoundException(`Exam ${id} not found`)
    return this.prisma.db.exam.update({
      where: { id },
      data: {
        ...(data.date && { date: new Date(data.date) }),
        ...(data.description !== undefined && { description: data.description }),
      },
    })
  }

  async remove(id: string) {
    const exam = await this.prisma.db.exam.findUnique({ where: { id } })
    if (!exam) throw new NotFoundException(`Exam ${id} not found`)
    return this.prisma.db.exam.delete({ where: { id } })
  }

  /** Returns the date of the next upcoming exam for a module, or null. */
  async getNextExamDate(moduleId: string): Promise<Date | null> {
    const exam = await this.prisma.db.exam.findFirst({
      where: { moduleId, date: { gt: new Date() } },
      orderBy: { date: 'asc' },
    })
    return exam?.date ?? null
  }
}
