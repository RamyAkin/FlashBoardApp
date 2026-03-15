class ModuleItem {
  const ModuleItem({
    required this.id,
    required this.name,
    required this.score,
    required this.description,
    required this.avgScore,
    required this.recall,
    required this.lastStudied,
    required this.totalCards,
    required this.topics,
    required this.lessons,
  });

  final String id;
  final String name;
  final double score;
  final String description;
  final int avgScore;
  final int recall;
  final String lastStudied;
  final int totalCards;
  final List<String> topics;
  final List<String> lessons;
}

class FlashCardItem {
  const FlashCardItem({
    required this.id,
    required this.front,
    required this.back,
  });

  final String id;
  final String front;
  final String back;
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.score,
    required this.isUser,
  });

  final int rank;
  final String name;
  final int score;
  final bool isUser;
}

const mockModules = <ModuleItem>[
  ModuleItem(
    id: '1',
    name: 'CS4IQ - Data Structures',
    score: 0.75,
    description:
        'Advanced data structures and algorithms covering trees and graphs.',
    avgScore: 75,
    recall: 82,
    lastStudied: '2024-03-12',
    totalCards: 142,
    topics: ['Topic 1', 'Topic 2', 'Topic 3'],
    lessons: ['Lesson 1', 'Lesson 2', 'Lesson 3', 'Lesson 4'],
  ),
  ModuleItem(
    id: '2',
    name: 'Mathematics 101',
    score: 0.82,
    description: 'Fundamental mathematics covering algebra and calculus.',
    avgScore: 88,
    recall: 91,
    lastStudied: '2024-03-13',
    totalCards: 98,
    topics: ['Topic 1', 'Topic 2'],
    lessons: ['Lesson 1', 'Lesson 2'],
  ),
  ModuleItem(
    id: '3',
    name: 'Biology Fundamentals',
    score: 0.68,
    description: 'Core biology concepts from cell structure to genetics.',
    avgScore: 68,
    recall: 74,
    lastStudied: '2024-03-10',
    totalCards: 76,
    topics: ['Topic 1', 'Topic 2'],
    lessons: ['Lesson 1', 'Lesson 2'],
  ),
  ModuleItem(
    id: '4',
    name: 'World History',
    score: 0.91,
    description:
        'Major world events from ancient civilisations to modern times.',
    avgScore: 91,
    recall: 88,
    lastStudied: '2024-03-14',
    totalCards: 110,
    topics: ['Topic 1', 'Topic 2', 'Topic 3'],
    lessons: ['Lesson 1', 'Lesson 2', 'Lesson 3'],
  ),
];

const mockCards = <FlashCardItem>[
  FlashCardItem(
    id: '1',
    front: 'What is a Binary Search Tree?',
    back: 'A node-based structure where left child < parent < right child.',
  ),
  FlashCardItem(
    id: '2',
    front: 'Explain Big O notation',
    back: 'Describes the upper bound of time or space complexity as input scales.',
  ),
  FlashCardItem(
    id: '3',
    front: 'What is a Hash Table?',
    back: 'Maps keys to values via a hash function, giving O(1) average lookup.',
  ),
];

const mockLeaderboard = <LeaderboardEntry>[
  LeaderboardEntry(rank: 1, name: 'You', score: 9993, isUser: true),
  LeaderboardEntry(rank: 2, name: 'Sarah K.', score: 9876, isUser: false),
  LeaderboardEntry(rank: 3, name: 'Mike T.', score: 9654, isUser: false),
  LeaderboardEntry(rank: 4, name: 'Emma L.', score: 9432, isUser: false),
  LeaderboardEntry(rank: 5, name: 'David R.', score: 9210, isUser: false),
  LeaderboardEntry(rank: 6, name: 'Lisa M.', score: 8998, isUser: false),
  LeaderboardEntry(rank: 7, name: 'Tom H.', score: 8776, isUser: false),
];
