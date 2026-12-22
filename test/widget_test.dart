import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notes_app/main.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/repositories/notes_repository.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> box;
  late InMemoryNotesRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('notes_app_widget_test_');
    Hive.init(tempDir.path);
    box = await Hive.openBox<dynamic>(NotesRepository.boxName);
    repository = InMemoryNotesRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(NotesApp(repository: repository));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan empty state saat belum ada catatan', (tester) async {
    await openApp(tester);

    expect(find.text('Catatan Saya'), findsOneWidget);
    expect(find.text('0 catatan tersimpan'), findsOneWidget);
    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.byKey(const Key('addNoteButton')), findsOneWidget);
  });

  testWidgets('menampilkan catatan yang sudah tersimpan di repository', (
    tester,
  ) async {
    await repository.saveNote(
      Note(
        title: 'Catatan Tersimpan',
        content: 'Data ini dibaca dari repository.',
        createdAt: DateTime(2026, 12, 22, 8),
        updatedAt: DateTime(2026, 12, 22, 8),
      ),
    );

    await openApp(tester);

    expect(find.text('Catatan Tersimpan'), findsOneWidget);
    expect(find.text('Data ini dibaca dari repository.'), findsOneWidget);
    expect(find.text('1 catatan tersimpan'), findsOneWidget);
  });

  testWidgets('tambah catatan baru lewat form dan kembali ke daftar', (
    tester,
  ) async {
    await openApp(tester);

    await tester.tap(find.byKey(const Key('addNoteButton')));
    await tester.pumpAndSettle();

    expect(find.text('Buat Catatan Baru'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('titleField')),
      'Belanja Bulanan',
    );
    await tester.enterText(
      find.byKey(const Key('contentField')),
      'Beli beras, telur, dan sayur.',
    );
    await tester.tap(find.byKey(const Key('saveNoteButton')));
    await tester.pumpAndSettle();

    expect(find.text('Catatan Saya'), findsOneWidget);
    expect(find.text('Belanja Bulanan'), findsOneWidget);
    expect(find.text('1 catatan tersimpan'), findsOneWidget);
    expect(repository.getAllNotes(), hasLength(1));
    expect(repository.getAllNotes().single.content, 'Beli beras, telur, dan sayur.');
  });

  testWidgets('validasi form menolak judul kosong', (tester) async {
    await openApp(tester);

    await tester.tap(find.byKey(const Key('addNoteButton')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('contentField')),
      'Isi tanpa judul',
    );
    await tester.tap(find.byKey(const Key('saveNoteButton')));
    await tester.pumpAndSettle();

    expect(find.text('Judul catatan tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Buat Catatan Baru'), findsOneWidget);
    expect(repository.getAllNotes(), isEmpty);
  });

  testWidgets('mengedit catatan memakai form yang sudah terisi', (tester) async {
    final saved = await repository.saveNote(
      Note(
        title: 'Judul Lama',
        content: 'Isi lama',
        createdAt: DateTime(2026, 12, 22, 8),
        updatedAt: DateTime(2026, 12, 22, 8),
      ),
    );

    await openApp(tester);

    await tester.tap(find.byKey(Key('edit_note_${saved.id}')));
    await tester.pumpAndSettle();

    expect(find.text('Edit Catatan'), findsOneWidget);
    final titleField = tester.widget<TextField>(
      find.byKey(const Key('titleField')),
    );
    final contentField = tester.widget<TextField>(
      find.byKey(const Key('contentField')),
    );
    expect(titleField.controller?.text, 'Judul Lama');
    expect(contentField.controller?.text, 'Isi lama');

    await tester.enterText(
      find.byKey(const Key('titleField')),
      'Jadwal Belajar Mingguan',
    );
    await tester.enterText(
      find.byKey(const Key('contentField')),
      'Senin: Matematika, Selasa: Informatika.',
    );
    await tester.tap(find.byKey(const Key('saveNoteButton')));
    await tester.pumpAndSettle();

    expect(find.text('Jadwal Belajar Mingguan'), findsOneWidget);
    expect(find.text('Judul Lama'), findsNothing);
    expect(find.text('1 catatan tersimpan'), findsOneWidget);

    final notes = repository.getAllNotes();
    expect(notes, hasLength(1));
    expect(notes.single.id, saved.id);
    expect(notes.single.title, 'Jadwal Belajar Mingguan');
  });

  testWidgets('hapus catatan meminta konfirmasi terlebih dahulu', (
    tester,
  ) async {
    final saved = await repository.saveNote(
      Note(
        title: 'Catatan Akan Dihapus',
        content: 'Isi catatan',
        createdAt: DateTime(2026, 12, 22, 8),
        updatedAt: DateTime(2026, 12, 22, 8),
      ),
    );

    await openApp(tester);

    await tester.tap(find.byKey(Key('delete_note_${saved.id}')));
    await tester.pumpAndSettle();

    expect(find.text('Hapus catatan?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    await tester.pumpAndSettle();

    expect(find.text('Catatan Akan Dihapus'), findsOneWidget);
    expect(repository.getAllNotes(), hasLength(1));

    await tester.tap(find.byKey(Key('delete_note_${saved.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.text('0 catatan tersimpan'), findsOneWidget);
    expect(repository.getAllNotes(), isEmpty);
  });
}


class InMemoryNotesRepository extends NotesRepository {
  final List<Note> _notes = [];
  int _nextId = 1;

  InMemoryNotesRepository(super.notesBox);

  @override
  List<Note> getAllNotes() {
    final notes = List<Note>.of(_notes);
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  @override
  Future<Note> saveNote(Note note) async {
    if (note.id == null) {
      final saved = note.copyWith(id: _nextId++);
      _notes.add(saved);
      return saved;
    }

    final updated = note.copyWith(updatedAt: DateTime.now());
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index == -1) {
      _notes.add(updated);
    } else {
      _notes[index] = updated;
    }
    return updated;
  }

  @override
  Future<void> deleteNote(int id) async {
    _notes.removeWhere((note) => note.id == id);
  }

  @override
  Future<void> deleteAll() async {
    _notes.clear();
  }
}
