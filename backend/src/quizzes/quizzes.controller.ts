import { Controller, Post, Get, Param, Body } from '@nestjs/common'
import { QuizzesService } from './quizzes.service'

@Controller('quizzes')
export class QuizzesController {
  constructor(private readonly quizzesService: QuizzesService) {}

  @Post()
  create(@Body() body: {
    moduleId: string
    name: string
    questions: {
      question: string
      options: string[]
      correctAnswers: number[]
      isMultiSelect: boolean
      explanation?: string
    }[]
  }) {
    return this.quizzesService.create(body)
  }

  @Get('module/:moduleId')
  findAllByModule(@Param('moduleId') moduleId: string) {
    return this.quizzesService.findAllByModule(moduleId)
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.quizzesService.findOne(id)
  }
}
