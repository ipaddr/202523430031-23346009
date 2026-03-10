import 'package:flutter/material.dart';
import '../services/auth/auth_service.dart';
import '../services/notes/notes_service.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotesView extends StatefulWidget {
  const NotesView({super.key});

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final AuthService authService = AuthService();
  final NotesService notesService = NotesService();

  final DatabaseReference notesRef = FirebaseDatabase.instance.ref("notes");

  // CREATE NOTE
  Future<void> addNoteDialog() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Note"),
          content: TextField(controller: controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                if (controller.text.trim().isEmpty) return;

                await notesService.createNote(controller.text.trim());

                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  // DELETE NOTE
  Future<void> deleteNote(int index) async {
    await notesService.deleteNote(index);
  }

  // EDIT NOTE
  Future<void> editNoteDialog(int index, String oldText) async {
    final controller = TextEditingController(text: oldText);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Note"),
          content: TextField(controller: controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                await notesService.updateNote(index, controller.text.trim());

                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  // SHARE NOTE
  Future<void> shareNote(BuildContext context, String noteText) async {
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Share Note"),
          content: TextField(
            controller: emailController,
            decoration: const InputDecoration(labelText: "Friend Email"),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: const Text("Share"),
              onPressed: () async {
                final email = emailController.text.trim();

                final usersRef = FirebaseDatabase.instance.ref("users");

                final snapshot = await usersRef.get();

                if (snapshot.value == null) return;

                final users = Map<dynamic, dynamic>.from(snapshot.value as Map);

                String? userId;

                users.forEach((key, value) {
                  if (value['email'] == email) {
                    userId = key;
                  }
                });

                if (userId != null) {
                  await notesRef.push().set({
                    'text': noteText,
                    'owners': {
                      userId!: true,
                      FirebaseAuth.instance.currentUser!.uid: true,
                    },
                  });
                }

                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notes"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addNoteDialog,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text("Welcome ${user?.email}"),
          ),
          Expanded(
            child: StreamBuilder<List<String>>(
              stream: notesService.allNotesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No notes frend"));
                }

                final notes = snapshot.data!;

                return ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final noteText = notes[index];

                    return ListTile(
                      title: Text(noteText),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.share),
                            onPressed: () {
                              shareNote(context, noteText);
                            },
                          ),

                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              editNoteDialog(index, noteText);
                            },
                          ),

                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              deleteNote(index);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
