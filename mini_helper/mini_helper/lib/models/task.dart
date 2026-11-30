enum TaskSource { classroom, moodle }

class Task {
  final String id;
  final TaskSource source;
  final String title;
  final String course;
  final DateTime due; // local time
  final bool done;

  const Task({
    required this.id,
    required this.source,
    required this.title,
    required this.course,
    required this.due,
    this.done = false,
  });

  Task copyWith({bool? done}) => Task(
        id: id,
        source: source,
        title: title,
        course: course,
        due: due,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'source': source.name,
        'title': title,
        'course': course,
        'due': due.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        source: TaskSource.values.byName(j['source'] as String),
        title: j['title'] as String,
        course: j['course'] as String,
        due: DateTime.parse(j['due'] as String),
      );
}
