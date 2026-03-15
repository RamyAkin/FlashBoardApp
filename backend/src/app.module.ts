import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { PrismaModule } from './prisma/prisma.module';
import { UsersModule } from './users/users.module';
import { ModulesModule } from './modules/modules.module';
import { LecturesModule } from './lectures/lectures.module';
import { TopicsModule } from './topics/topics.module';
import { CardsModule } from './cards/cards.module';
import { ReviewQueueModule } from './review-queue/review-queue.module';
import { ReviewModule } from './review/review.module';
import { QuizzesModule } from './quizzes/quizzes.module';
import { ChatModule } from './chat/chat.module';
import { ExamsModule } from './exams/exams.module';

@Module({
  imports: [PrismaModule, UsersModule, ModulesModule, LecturesModule, TopicsModule, CardsModule, ReviewQueueModule, ReviewModule, QuizzesModule, ChatModule, ExamsModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
