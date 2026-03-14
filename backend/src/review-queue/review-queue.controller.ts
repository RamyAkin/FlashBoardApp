import { Controller, Get, Param } from '@nestjs/common'
import { ReviewQueueService } from './review-queue.service'

@Controller('review-queue')
export class ReviewQueueController {
  constructor(private readonly reviewQueueService: ReviewQueueService) {}

  // GET /review-queue/:userId
  // Returns today's cards for a user in priority order:
  // LAPSED → overdue → new (up to daily budget) → upcoming (within 2 days)
  @Get(':userId')
  getQueue(@Param('userId') userId: string) {
    return this.reviewQueueService.getQueue(userId)
  }

  // GET /review-queue/:userId/module/:moduleId
  // Same as above but scoped to a single module
  @Get(':userId/module/:moduleId')
  getQueueByModule(
    @Param('userId') userId: string,
    @Param('moduleId') moduleId: string,
  ) {
    return this.reviewQueueService.getQueue(userId, moduleId)
  }
}
