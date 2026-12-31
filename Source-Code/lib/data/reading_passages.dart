class ReadingPassage {
  final String id;
  final String title;
  final String category;
  final String level;
  final List<String> sentences;

  const ReadingPassage({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.sentences,
  });

  int get wordCount => sentences.fold(
        0,
        (sum, s) => sum + s.trim().split(RegExp(r'\s+')).length,
      );
}

const List<ReadingPassage> kReadingPassages = [
  ReadingPassage(
    id: 'read_beg_1',
    title: 'A Sunny Morning Walk',
    category: 'Daily Life',
    level: 'Beginner',
    sentences: [
      'Every morning I walk to the small park near my home.',
      'The air feels cool and fresh under the bright blue sky.',
      'Birds sing softly in the tall green trees beside the path.',
      'I smile at my neighbors and say hello as we pass.',
    ],
  ),
  ReadingPassage(
    id: 'read_int_1',
    title: 'Building Better Habits',
    category: 'Personal Growth',
    level: 'Intermediate',
    sentences: [
      'Consistent daily practice often achieves more than rare bursts of effort.',
      'When you dedicate just five minutes to reading aloud, your rhythm improves naturally.',
      'Over several weeks, unfamiliar phrases begin to feel comfortable and automatic.',
      'Celebrate small milestones because steady progress builds lasting confidence.',
    ],
  ),
  ReadingPassage(
    id: 'read_adv_1',
    title: 'The Art of Clear Communication',
    category: 'Career & Leadership',
    level: 'Advanced',
    sentences: [
      'Effective communicators prioritize clarity and empathy over unnecessary complexity.',
      'By pausing strategically between key ideas, speakers allow listeners to absorb nuance.',
      'Adapting tone and pacing to the audience transforms routine updates into compelling narratives.',
      'Ultimately, fluency is measured not by speed alone, but by how effortlessly understanding flows.',
    ],
  ),
];
