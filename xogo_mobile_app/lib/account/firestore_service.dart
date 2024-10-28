import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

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

  Future<void> addTask(String category, String task, String notes) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await tasks.add({
          'category': category,
          'task': task,
          'notes': notes,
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
        'settings2': 2,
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

    Future<void> updateTaskCompletion(String taskId, bool completed) async {
    try {
      await tasks.doc(taskId).update({'completed': completed});
    } catch (e) {
      print('Error updating task completion: $e');
    }
  }

    Future<void> deleteAllCompletedTasks(String clientId) async {
    try {
      final completedTasksSnapshot = await tasks
          .where('uid', isEqualTo: clientId)
          .where('completed', isEqualTo: true)
          .get();

      for (var doc in completedTasksSnapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print('Error deleting completed tasks: $e');
    }
  }

  Future<void> saveTokenToFirestore() async {
    try {
      // Fetch the current Firebase Messaging token
      String? token = await FirebaseMessaging.instance.getToken();
      final user = FirebaseAuth.instance.currentUser;

      // Ensure both the token and the user are not null
      if (token != null && user != null) {
        // Save the token to Firestore under the user's UID
        await FirebaseFirestore.instance
            .collection('user_tokens')
            .doc(user.uid)
            .set({
          'token': token,
          'createdAt': FieldValue.serverTimestamp(), // Save the timestamp
        });
        print('FCM Token saved to Firestore for user: ${user.uid}');
      } else {
        // Handle cases where token or user is null
        if (token == null) {
          print('Error: Failed to fetch FCM token');
        }
        if (user == null) {
          print('Error: No user is currently logged in');
        }
      }
    } catch (e) {
      // Log any errors that occur during the process
      print('Error saving FCM token to Firestore: $e');
    }
  }

   Future<void> addTaskForClient(
      String clientId, String category, String task, String notes) async {
    try {
      await tasks.add({
        'category': category,
        'task': task,
        'notes': notes,
        'completed': false,
        'timestamp': DateTime.now(),
        'uid': clientId, // Associate the task with the clientId
      });
    } catch (e) {
      // Handle errors here
      print('Error adding task: $e');
      throw e;
    }
  }
}
