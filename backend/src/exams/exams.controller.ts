import { Controller, Post, Get, Patch, Delete, Param, Body } from '@nestjs/common'
import { ExamsService } from './exams.service'

@Controller('exams')
export class ExamsController {
  constructor(private readonly examsService: ExamsService) {}

  @Post()
  create(@Body() body: { moduleId: string; date: string; description?: string }) {
    return this.examsService.create(body.moduleId, body.date, body.description)
  }

  @Get('module/:moduleId')
  findAllByModule(@Param('moduleId') moduleId: string) {
    return this.examsService.findAllByModule(moduleId)
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() body: { date?: string; description?: string }) {
    return this.examsService.update(id, body)
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.examsService.remove(id)
  }
}
