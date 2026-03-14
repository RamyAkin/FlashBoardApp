import { Controller, Post, Get, Param, Body } from '@nestjs/common'
import { CardsService } from './cards.service'

@Controller('cards')
export class CardsController {
  constructor(private readonly cardsService: CardsService) {}

  // POST /cards
  // Body: { topicId, cards: [{ front, back }] }
  // Bulk creates cards under a topic — called by the AI pipeline after generating flashcards
  // Automatically fills lectureId and moduleId from the topic
  @Post()
  create(@Body() body: { topicId: string; cards: { front: string; back: string }[] }) {
    return this.cardsService.createMany(body.topicId, body.cards)
  }

  // GET /cards/module/:moduleId
  // Returns all cards for a module
  @Get('module/:moduleId')
  findByModule(@Param('moduleId') moduleId: string) {
    return this.cardsService.findAllByModule(moduleId)
  }

  // GET /cards/lecture/:lectureId
  // Returns all cards for a specific lecture
  @Get('lecture/:lectureId')
  findByLecture(@Param('lectureId') lectureId: string) {
    return this.cardsService.findAllByLecture(lectureId)
  }
}
