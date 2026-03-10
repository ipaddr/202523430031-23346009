import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotesService {
  final DatabaseReference notesRef = FirebaseDatabase.instance.ref("notes");

  // GET NOTES
  Future<List<String>> getNotes() async {
    final snapshot = await notesRef.get();

    if (snapshot.value == null) {
      return [];
    }

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);

    return data.values.map((note) => note['text'] as String).toList();
  }

  // CREATE NOTE
  Future<void> createNote(String text) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await notesRef.push().set({
      "text": text,
      "owners": {uid: true},
    });
  }

  // DELETE NOTE
  Future<void> deleteNote(int index) async {
    final snapshot = await notesRef.get();

    if (snapshot.value == null) return;

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
    final keys = data.keys.toList();

    await notesRef.child(keys[index]).remove();
  }

  // UPDATE NOTE
  Future<void> updateNote(int index, String newText) async {
    final snapshot = await notesRef.get();

    if (snapshot.value == null) return;

    final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
    final keys = data.keys.toList();

    await notesRef.child(keys[index]).update({'text': newText});
  }

  Stream<List<String>> allNotesStream() {
    return notesRef.onValue.map((event) {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return [];

      final uid = user.uid;

      final data = event.snapshot.value;

      if (data == null) return [];

      final notesMap = Map<dynamic, dynamic>.from(data as Map);

      final notes = notesMap.values
          .where((note) {
            final owners = Map<dynamic, dynamic>.from(note['owners'] ?? {});
            return owners.containsKey(uid);
          })
          .map((note) => note['text'] as String)
          .toList();

      return notes;
    });
  }
}
