import { Controller, Post, Get, Param, Body } from '@nestjs/common'
import { LecturesService } from './lectures.service'

@Controller('lectures')
export class LecturesController {
  constructor(private readonly lecturesService: LecturesService) {}

  // POST /lectures
  // Body: { moduleId, name }
  // Creates a new lecture under the given module
  @Post()
  create(@Body() body: { moduleId: string; name: string }) {
    return this.lecturesService.create(body.moduleId, body.name)
  }

  // GET /lectures/:moduleId
  // Returns all lectures for a module with topic and card counts
  @Get(':moduleId')
  findAllByModule(@Param('moduleId') moduleId: string) {
    return this.lecturesService.findAllByModule(moduleId)
  }
}
