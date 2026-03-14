import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'

interface CreateQuestionDto {
  question: string
  options: string[]
  correctAnswers: number[]
  isMultiSelect: boolean
  explanation?: string
}

interface CreateQuizDto {
  moduleId: string
  name: string
  questions: CreateQuestionDto[]
}

@Injectable()
export class QuizzesService {
  constructor(private readonly prisma: PrismaService) {}

  async create(dto: CreateQuizDto) {
    const module = await this.prisma.db.module.findUnique({ where: { id: dto.moduleId } })
    if (!module) throw new NotFoundException(`Module ${dto.moduleId} not found`)

    return this.prisma.db.quiz.create({
      data: {
        moduleId: dto.moduleId,
        name: dto.name,
        questions: { create: dto.questions },
      },
      include: { questions: true },
    })
  }

  findAllByModule(moduleId: string) {
    return this.prisma.db.quiz.findMany({
      where: { moduleId },
      orderBy: { createdAt: 'asc' },
      include: { _count: { select: { questions: true } } },
    })
  }

  async findOne(id: string) {
    const quiz = await this.prisma.db.quiz.findUnique({
      where: { id },
      include: { questions: true },
    })
    if (!quiz) throw new NotFoundException(`Quiz ${id} not found`)
    return quiz
  }
}
