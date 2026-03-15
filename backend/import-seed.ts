import { PrismaClient } from '@prisma/client'
import { readFileSync } from 'fs'

const prisma = new PrismaClient()

async function main() {

  const seed = JSON.parse(readFileSync('../data/seeds/ai_seed.json', 'utf-8'))

  // Clear existing data in reverse dependency order
  await prisma.reviewLog.deleteMany()
  await prisma.card.deleteMany()
  await prisma.topic.deleteMany()
  await prisma.lecture.deleteMany()
  await prisma.leaderboardScore.deleteMany()
  await prisma.leaderboardSubscription.deleteMany()
  await prisma.leaderboard.deleteMany()
  await prisma.question.deleteMany()
  await prisma.quiz.deleteMany()
  await prisma.pdf.deleteMany()
  await prisma.module.deleteMany()
  await prisma.user.deleteMany()

  // Insert in dependency order
  for (const u of seed.users) {
    await prisma.user.create({ data: u })
  }
  console.log(`Users: ${seed.users.length}`)

  for (const m of seed.modules) {
    await prisma.module.create({ data: m })
  }
  console.log(`Modules: ${seed.modules.length}`)

  for (const l of seed.lectures) {
    await prisma.lecture.create({ data: l })
  }
  console.log(`Lectures: ${seed.lectures.length}`)

  for (const t of seed.topics) {
    await prisma.topic.create({ data: t })
  }
  console.log(`Topics: ${seed.topics.length}`)

  for (const c of seed.cards) {
    await prisma.card.create({ data: c })
  }
  console.log(`Cards: ${seed.cards.length}`)

  for (const q of seed.quizzes ?? []) {
    await prisma.quiz.create({ data: q })
  }
  console.log(`Quizzes: ${seed.quizzes?.length ?? 0}`)

  for (const q of seed.questions ?? []) {
    await prisma.question.create({ data: q })
  }
  console.log(`Questions: ${seed.questions?.length ?? 0}`)

  console.log('Seed import complete!')
  await prisma.$disconnect()
}

main()
