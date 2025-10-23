import 'package:cloud_firestore/cloud_firestore.dart';
import 'todo.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TodoService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  TodoService(this._auth);

  CollectionReference<Map<String, dynamic>> _todosRef(String uid) =>
      _db.collection('users').doc(uid).collection('todos');

  Stream<List<Todo>> WatchTodos(String uid) {
    return _todosRef(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Todo.fromDoc(d)).toList());
  }

  Future<void> addTodo(String uid, String title) async {
    final todo = Todo(id: 'new', title: title, done: false, createdAt: null);
    await _todosRef(uid).add(todo.toMapForCreate());
  }

  Future<void> setDone(String uid, String todoId, bool done) async {
    return _todosRef(uid).doc(todoId).update({'done': done});
  }

  Future<void> DeleteTodo(String uid, String todoId) async {
    return _todosRef(uid).doc(todoId).delete();
  }
}
