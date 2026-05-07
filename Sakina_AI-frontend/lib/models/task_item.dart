class TaskItem {
  String? id;
  String title;
  String? description;
  String deadline;
  bool completed;

  TaskItem({
    this.id,
    required this.title,
    this.description,
    required this.deadline,
    required this.completed,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    deadline: json['deadline'],
    completed: json['completed'],
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'title': title,
    'description': description,
    'deadline': deadline,
    'completed': completed,
  };
}
