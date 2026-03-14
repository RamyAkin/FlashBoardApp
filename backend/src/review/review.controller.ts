import { Controller, Post, Body } from '@nestjs/common'
import { ReviewService } from './review.service'

@Controller('review')
export class ReviewController {
  constructor(private readonly reviewService: ReviewService) {}

  // POST /review
  // Body: { cardId, rating } where rating is 1–4 (1=Again, 2=Hard, 3=Good, 4=Easy)
  // Updates card stability, retrievability, state, nextReview, lapseCount
  // Writes a ReviewLog entry — both in a single transaction
  @Post()
  submit(@Body() body: { cardId: string; rating: number }) {
    return this.reviewService.submitRating(body.cardId, body.rating)
  }
}
