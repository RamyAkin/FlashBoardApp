import { Controller, Post, Get, Patch, Param, Body } from '@nestjs/common'
import { UsersService } from './users.service'

@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  // POST /users
  // Body: { name, email, examDate?, dailyCardLimit? }
  // Creates user if not exists (upsert by email), returns user
  @Post()
  upsert(
    @Body()
    body: {
      name: string
      email: string
      examDate?: string
      dailyCardLimit?: number
    },
  ) {
    return this.usersService.upsert(body)
  }

  // GET /users/email/:email
  // Returns user by email (used on login to retrieve userId)
  @Get('email/:email')
  findByEmail(@Param('email') email: string) {
    return this.usersService.findByEmail(email)
  }

  // GET /users/:id
  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.usersService.findOne(id)
  }

  // PATCH /users/:id
  // Body: { name?, examDate?, dailyCardLimit?, leaderboardOpt? }
  @Patch(':id')
  update(
    @Param('id') id: string,
    @Body()
    body: {
      name?: string
      examDate?: string
      dailyCardLimit?: number
      leaderboardOpt?: boolean
    },
  ) {
    return this.usersService.update(id, body)
  }
}
