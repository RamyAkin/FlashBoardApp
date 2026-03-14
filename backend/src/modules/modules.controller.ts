import { Controller, Post, Get, Patch, Param, Body } from '@nestjs/common'
import { ModulesService } from './modules.service'

@Controller('modules')
export class ModulesController {
  constructor(private readonly modulesService: ModulesService) {}

  // POST /modules
  // Body: { userId, name }
  // Creates a new module for the given user
  @Post()
  create(@Body() body: { userId: string; name: string }) {
    return this.modulesService.create(body.userId, body.name)
  }

  // GET /modules/user/:userId
  // Returns all modules for a user, newest first
  @Get('user/:userId')
  findAllByUser(@Param('userId') userId: string) {
    return this.modulesService.findAllByUser(userId)
  }

  // GET /modules/:id
  // Returns a single module with its lecture count
  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.modulesService.findOne(id)
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() body: { name?: string; summary?: string }) {
    return this.modulesService.update(id, body)
  }
}
