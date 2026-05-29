import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final _db = FirebaseDatabase.instance.ref();

  Future<void> addTask(String userId, String title, String category) async {
    await _db.child('users/$userId/tasks').push().set({
      'title': title,
      'isDone': false,
      'category': category,
    });
  }

  Future<void> updateTask(
      String userId, String taskId, Map<String, dynamic> data) async {
    await _db.child('users/$userId/tasks/$taskId').update(data);
  }

  Future<void> deleteTask(String userId, String taskId) async {
    await _db.child('users/$userId/tasks/$taskId').remove();
  }

  Future<void> saveDailySnapshot(
      String userId, int score, int completed, int total) async {
    final String dateKey =
        DateTime.now().toString().split(' ')[0]; // Result: "2025-12-16"

    await _db.child('history').child(userId).child(dateKey).set({
      'score': score,
      'completed': completed,
      'total': total,
      'timestamp': ServerValue.timestamp,
    });
  }

  Stream<DatabaseEvent> getHistoryStream(String userId) {
    return _db
        .child('history')
        .child(userId)
        .limitToLast(7)
        .onValue
        .asBroadcastStream();
  }

  Future<void> archiveAndCleanup(
      String userId, int score, int completed, int total) async {
    final String dateKey = DateTime.now().toString().split(' ')[0];

    await _db.child('history').child(userId).child(dateKey).set({
      'score': score,
      'completed': completed,
      'total': total,
      'timestamp': ServerValue.timestamp,
    });

    await _db.child('tasks').child(userId).remove();
  }

  Stream<DatabaseEvent> getTasksStream(String userId) {
    return _db
        .child('users/$userId/tasks')
        .onValue
        .asBroadcastStream(); // ✅ ADD .asBroadcastStream()
  }
}
