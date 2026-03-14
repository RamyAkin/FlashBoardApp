/*
  Warnings:

  - You are about to drop the column `correctAnswer` on the `Question` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "Module" ADD COLUMN     "summary" TEXT;

-- AlterTable
ALTER TABLE "Question" DROP COLUMN "correctAnswer",
ADD COLUMN     "correctAnswers" INTEGER[],
ADD COLUMN     "explanation" TEXT,
ADD COLUMN     "isMultiSelect" BOOLEAN NOT NULL DEFAULT false;
