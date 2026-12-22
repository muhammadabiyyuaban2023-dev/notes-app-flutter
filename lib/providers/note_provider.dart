import 'package:flutter/foundation.dart';
import '../models/note_model.dart';

class NoteProvider with ChangeNotifier {
  final List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  int get totalNotes => _notes.length;

  Note? findById(int id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  void addNote(Note newNote) {
    _notes.insert(0, newNote);
    notifyListeners();
  }

  void updateNote(Note updatedNote) {
    final index = _notes.indexWhere((note) => note.id == updatedNote.id);
    if (index == -1) return;
    _notes[index] = updatedNote;
    notifyListeners();
  }

  void deleteNote(int id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
