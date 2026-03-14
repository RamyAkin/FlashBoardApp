import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'

@Injectable()
export class ModulesService {
  constructor(private readonly prisma: PrismaService) {}

  create(userId: string, name: string) {
    return this.prisma.db.module.create({
      data: { userId, name },
    })
  }

  findAllByUser(userId: string) {
    return this.prisma.db.module.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    })
  }

  async update(id: string, data: { name?: string; summary?: string }) {
    const module = await this.prisma.db.module.findUnique({ where: { id } })
    if (!module) throw new NotFoundException(`Module ${id} not found`)
    return this.prisma.db.module.update({ where: { id }, data })
  }

  async findOne(id: string) {
    const module = await this.prisma.db.module.findUnique({
      where: { id },
      include: {
        _count: { select: { lectures: true } },
      },
    })
    if (!module) throw new NotFoundException(`Module ${id} not found`)
    return module
  }
}
