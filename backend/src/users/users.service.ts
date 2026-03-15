import { Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../prisma/prisma.service'

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  upsert(data: { name: string; email: string; examDate?: string; dailyCardLimit?: number }) {
    return this.prisma.db.user.upsert({
      where: { email: data.email },
      update: { name: data.name },
      create: {
        name: data.name,
        email: data.email,
        examDate: data.examDate ? new Date(data.examDate) : null,
        dailyCardLimit: data.dailyCardLimit ?? 20,
      },
    })
  }

  async findByEmail(email: string) {
    const user = await this.prisma.db.user.findUnique({ where: { email } })
    if (!user) throw new NotFoundException(`User with email ${email} not found`)
    return user
  }

  async findOne(id: string) {
    const user = await this.prisma.db.user.findUnique({ where: { id } })
    if (!user) throw new NotFoundException(`User ${id} not found`)
    return user
  }

  async update(
    id: string,
    data: { name?: string; examDate?: string; dailyCardLimit?: number; leaderboardOpt?: boolean },
  ) {
    const user = await this.prisma.db.user.findUnique({ where: { id } })
    if (!user) throw new NotFoundException(`User ${id} not found`)
    return this.prisma.db.user.update({
      where: { id },
      data: {
        ...data,
        examDate: data.examDate ? new Date(data.examDate) : undefined,
      },
    })
  }
}
