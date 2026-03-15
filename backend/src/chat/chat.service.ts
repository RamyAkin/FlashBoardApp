import { Injectable, NotFoundException } from '@nestjs/common'
import OpenAI from 'openai'
import { PrismaService } from '../prisma/prisma.service'

@Injectable()
export class ChatService {
  private readonly openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY })

  constructor(private readonly prisma: PrismaService) {}

  async send(moduleId: string, message: string): Promise<{ reply: string }> {
    const module = await this.prisma.db.module.findUnique({ where: { id: moduleId } })
    if (!module) throw new NotFoundException(`Module ${moduleId} not found`)

    const systemPrompt = module.summary
      ? `You are a concise study assistant for the module "${module.name}". Use this module context:\n\n${module.summary}\n\nAnswer questions clearly and briefly. Focus on exam-relevant content.`
      : `You are a concise study assistant for the module "${module.name}". Help the student understand key concepts for their exam.`

    const response = await this.openai.chat.completions.create({
      model: 'gpt-4o-mini',
      max_completion_tokens: 512,
      messages: [
        { role: 'system', content: systemPrompt },
        { role: 'user', content: message },
      ],
    })

    const reply = response.choices[0]?.message?.content ?? ''
    return { reply }
  }
}
