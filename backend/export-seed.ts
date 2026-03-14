import { PrismaClient } from '@prisma/client'
import { writeFileSync, mkdirSync } from 'fs'

const prisma = new PrismaClient()

async function main() {
  const [users, modules, lectures, topics, cards, quizzes, questions] = await Promise.all([
    prisma.user.findMany(),
    prisma.module.findMany(),
    prisma.lecture.findMany(),
    prisma.topic.findMany(),
    prisma.card.findMany(),
    prisma.quiz.findMany(),
    prisma.question.findMany(),
  ])

  const seed = { users, modules, lectures, topics, cards, quizzes, questions }
  mkdirSync('../data/seeds', { recursive: true })
  writeFileSync('../data/seeds/ai_seed.json', JSON.stringify(seed, null, 2))
  console.log(`Users: ${users.length}`)
  console.log(`Modules: ${modules.length}`)
  console.log(`Lectures: ${lectures.length}`)
  console.log(`Topics: ${topics.length}`)
  console.log(`Cards: ${cards.length}`)
  console.log(`Quizzes: ${quizzes.length}`)
  console.log(`Questions: ${questions.length}`)
  console.log('Written to data/seeds/ai_seed.json')
  await prisma.$disconnect()
}

main()
