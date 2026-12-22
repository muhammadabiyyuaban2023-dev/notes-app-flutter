import 'package:flutter_test/flutter_test.dart';

import 'package:app_notes/models/note_model.dart';
import 'package:app_notes/providers/note_provider.dart';

void main() {
  group('Note model', () {
    test('toMap dan fromMap menghasilkan data yang sama', () {
      final note = Note(
        id: 1,
        title: 'Belanja Bulanan',
        content: 'Beras, telur, minyak goreng.',
        createdAt: DateTime(2026, 12, 22, 9, 30),
      );

      final restored = Note.fromMap(note.toMap());

      expect(restored.id, note.id);
      expect(restored.title, note.title);
      expect(restored.content, note.content);
      expect(restored.createdAt, note.createdAt);
    });

    test('copyWith hanya mengubah field yang diberikan', () {
      final note = Note(
        id: 7,
        title: 'Judul Lama',
        content: 'Isi lama',
        createdAt: DateTime(2026, 12, 22, 10),
      );

      final updated = note.copyWith(title: 'Judul Baru');

      expect(updated.id, 7);
      expect(updated.title, 'Judul Baru');
      expect(updated.content, 'Isi lama');
      expect(updated.createdAt, note.createdAt);
    });
  });

  group('NoteProvider', () {
    test('add, update, dan delete memperbarui daftar catatan', () {
      final provider = NoteProvider();
      final note = Note(
        id: 1,
        title: 'Catatan 1',
        content: 'Isi catatan',
        createdAt: DateTime(2026, 12, 22),
      );

      provider.addNote(note);
      expect(provider.totalNotes, 1);
      expect(provider.notes.first.title, 'Catatan 1');

      provider.updateNote(note.copyWith(title: 'Catatan Diperbarui'));
      expect(provider.notes.first.title, 'Catatan Diperbarui');

      provider.deleteNote(1);
      expect(provider.totalNotes, 0);
    });
  });
}
