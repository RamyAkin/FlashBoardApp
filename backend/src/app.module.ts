import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { PrismaModule } from './prisma/prisma.module';
import { ModulesModule } from './modules/modules.module';
import { LecturesModule } from './lectures/lectures.module';
import { TopicsModule } from './topics/topics.module';
import { CardsModule } from './cards/cards.module';
import { ReviewQueueModule } from './review-queue/review-queue.module';
import { ReviewModule } from './review/review.module';
import { QuizzesModule } from './quizzes/quizzes.module';

@Module({
  imports: [PrismaModule, ModulesModule, LecturesModule, TopicsModule, CardsModule, ReviewQueueModule, ReviewModule, QuizzesModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
