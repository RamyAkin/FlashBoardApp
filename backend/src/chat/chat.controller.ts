import { Controller, Post, Body } from '@nestjs/common'
import { ChatService } from './chat.service'

@Controller('chat')
export class ChatController {
  constructor(private readonly chatService: ChatService) {}

  @Post()
  send(@Body() body: { moduleId: string; message: string }) {
    return this.chatService.send(body.moduleId, body.message)
  }
}
