import 'package:firebase_database/firebase_database.dart';

class RealtimeNotesService {
  final DatabaseReference _notesRef = FirebaseDatabase.instance.ref('notes');

  Future<void> createNote({
    required String userId,
    required String text,
  }) async {
    await _notesRef.push().set({
      'owners': {userId: true},
      'text': text,
    });
  }

  Stream<DatabaseEvent> allNotes() {
    return _notesRef.onValue;
  }

  Future<void> deleteNote(String key) async {
    await _notesRef.child(key).remove();
  }

  Future<void> updateNote({
    required String key,
    required String newText,
  }) async {
    await _notesRef.child(key).update({'text': newText});
  }
}
