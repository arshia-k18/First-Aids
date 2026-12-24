class Part {
  final String id;
  final int number;
  final String title;
  final String titleEn;
  final int lessonsCount;
  final bool isLocked;

  const Part({
    required this.id,
    required this.number,
    required this.title,
    required this.titleEn,
    required this.lessonsCount,
    required this.isLocked,
  });

  factory Part.fromJson(Map<String, dynamic> json) {
    return Part(
      id: json['id'] as String,
      number: json['number'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      titleEn: json['title_en'] as String? ?? '',
      lessonsCount: json['lessons_count'] as int? ?? 0,
      isLocked: json['is_locked'] as bool? ?? false,
    );
  }
}