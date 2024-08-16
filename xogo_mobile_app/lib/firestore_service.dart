import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final CollectionReference notes =
      FirebaseFirestore.instance.collection('notes');
  final CollectionReference tasks =
      FirebaseFirestore.instance.collection('tasks');
  final CollectionReference profiles =
      FirebaseFirestore.instance.collection('profiles');

  Future<void> addNote(String note) async {
    try {
      await notes.add({'note': note, 'timestamp': Timestamp.now()});
    } catch (e) {
      print('Error adding note: $e');
    }
  }

  Future<void> addTask(String category,String task, String notes) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await tasks.add({
          'category': category,
          'task': task,
          'notes' : notes,
          'timestamp': Timestamp.now(),
          'uid': user.uid,
          'completed': false,
          
        });
      } else {
        print('No user is currently signed in.');
      }
    } catch (e) {
      print('Error adding task: $e');
    }
  }

 Future<void> addProfile(String profile) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      String uid = '0'; // Default UID for not logged in users

      if (user != null) {
        uid = user.uid; // Actual UID for logged in users
      }

      await profiles.add({
        'profile_name': profile,
        'settings1': 1,
        'settings2' : 2,
        'created_time': Timestamp.now(),
        'uid': uid,
      });

    } catch (e) {
      print('Error adding profile: $e');
    }
  }

  Stream<QuerySnapshot> getTaskStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return tasks
          .where('uid', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .snapshots();
    } else {
      return Stream.empty();
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await tasks.doc(taskId).delete();
    } catch (e) {
      print('Error deleting task: $e');
    }
  }

  Future<void> completeTask(String taskId) async {
    try {
      await tasks.doc(taskId).update({'completed': true});
      //await tasks.doc(taskId).delete();
    } catch (e) {
      print('Error completing task: $e');
    }
  }
}
