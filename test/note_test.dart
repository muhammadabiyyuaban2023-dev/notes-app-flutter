import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/models/note.dart';

void main() {
  group('Note', () {
    final createdAt = DateTime(2026, 12, 22, 8, 30);
    final updatedAt = DateTime(2026, 12, 22, 9, 45);

    final note = Note(
      id: 7,
      title: 'Belanja Bulanan',
      content: 'Beli beras, telur, dan sayur.',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );

    test('toMap menyimpan seluruh field dalam format yang benar', () {
      final map = note.toMap();

      expect(map['id'], 7);
      expect(map['title'], 'Belanja Bulanan');
      expect(map['content'], 'Beli beras, telur, dan sayur.');
      expect(map['createdAt'], createdAt.millisecondsSinceEpoch);
      expect(map['updatedAt'], updatedAt.millisecondsSinceEpoch);
    });

    test('fromMap mengembalikan Note yang sama dengan toMap', () {
      final result = Note.fromMap(note.toMap());

      expect(result, note);
      expect(result.id, note.id);
      expect(result.createdAt, createdAt);
      expect(result.updatedAt, updatedAt);
    });

    test('fromMap memberi nilai default untuk field yang tidak ada', () {
      final result = Note.fromMap(<String, dynamic>{
        'createdAt': createdAt.millisecondsSinceEpoch,
      });

      expect(result.id, isNull);
      expect(result.title, isEmpty);
      expect(result.content, isEmpty);
      expect(result.updatedAt, createdAt);
    });

    test('copyWith hanya mengubah field yang diberikan', () {
      final edited = note.copyWith(title: 'Belanja Mingguan');

      expect(edited.id, note.id);
      expect(edited.title, 'Belanja Mingguan');
      expect(edited.content, note.content);
      expect(edited.createdAt, note.createdAt);
      expect(edited.updatedAt, note.updatedAt);
    });

    test('dua Note dengan nilai sama dianggap equal', () {
      final another = Note(
        id: 7,
        title: 'Belanja Bulanan',
        content: 'Beli beras, telur, dan sayur.',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      expect(another, note);
    });
  });
}
