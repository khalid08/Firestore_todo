import 'package:cloud_firestore/cloud_firestore.dart';

class Todo {
  final String id;
  final String title;
  final bool done;
  final DateTime? createdAt;

  Todo({
    required this.id,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  factory Todo.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final ts = data['createAt'];

    return Todo(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      done: (data['done'] ?? false) as bool,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMapForCreate() => {
    'title': title,
    'done': done,
    'CreatedAt': FieldValue.serverTimestamp(),
  };
}
