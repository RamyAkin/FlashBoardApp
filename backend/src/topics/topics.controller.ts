import { Controller, Post, Body } from '@nestjs/common'
import { TopicsService } from './topics.service'

@Controller('topics')
export class TopicsController {
  constructor(private readonly topicsService: TopicsService) {}

  // POST /topics
  // Body: { lectureId, name }
  // Creates a new topic under the given lecture
  @Post()
  create(@Body() body: { lectureId: string; name: string }) {
    return this.topicsService.create(body.lectureId, body.name)
  }
}
