import { Module } from '@nestjs/common';
import { ReviewQueueService } from './review-queue.service';
import { ReviewQueueController } from './review-queue.controller';

@Module({
  providers: [ReviewQueueService],
  controllers: [ReviewQueueController]
})
export class ReviewQueueModule {}
