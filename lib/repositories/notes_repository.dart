import 'package:hive/hive.dart';

import '../models/note.dart';

class NotesRepository {
  static const String boxName = 'notesBox';

  final Box<dynamic> notesBox;

  NotesRepository(this.notesBox);

  static Future<NotesRepository> open() async {
    final box = await Hive.openBox<dynamic>(boxName);
    return NotesRepository(box);
  }

  List<Note> getAllNotes() {
    final notes = <Note>[];

    for (final value in notesBox.values) {
      if (value is Map) {
        final note = Note.fromMap(Map<String, dynamic>.from(value));
        if (note.id != null) {
          notes.add(note);
        }
      }
    }

    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  Future<Note> saveNote(Note note) async {
    if (note.id == null) {
      final id = await notesBox.add(note.toMap());
      final savedNote = note.copyWith(id: id);
      await notesBox.put(id, savedNote.toMap());
      return savedNote;
    }

    final updatedNote = note.copyWith(updatedAt: DateTime.now());
    await notesBox.put(note.id!, updatedNote.toMap());
    return updatedNote;
  }

  Future<void> deleteNote(int id) async {
    await notesBox.delete(id);
  }

  Future<void> deleteAll() async {
    await notesBox.clear();
  }

  Future<void> close() => notesBox.close();
}
