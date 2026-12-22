import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/repositories/notes_repository.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> box;
  late NotesRepository repository;

  final baseTime = DateTime(2026, 12, 22, 8);

  Note buildNote({
    String title = 'Catatan',
    String content = 'Isi catatan',
    DateTime? createdAt,
    int? id,
  }) {
    final time = createdAt ?? baseTime;
    return Note(
      id: id,
      title: title,
      content: content,
      createdAt: time,
      updatedAt: time,
    );
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('notes_app_repo_test_');
    Hive.init(tempDir.path);
    box = await Hive.openBox<dynamic>(NotesRepository.boxName);
    repository = NotesRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('saveNote pada catatan baru memberikan id dan menyimpannya', () async {
    final saved = await repository.saveNote(
      buildNote(title: 'Belanja Bulanan'),
    );

    expect(saved.id, isNotNull);
    expect(repository.getAllNotes(), hasLength(1));
    expect(repository.getAllNotes().single.title, 'Belanja Bulanan');
    expect(box.get(saved.id), isA<Map>());
  });

  test('getAllNotes mengurutkan catatan dari yang terbaru', () async {
    await repository.saveNote(
      buildNote(title: 'Lama', createdAt: DateTime(2026, 12, 20, 8)),
    );
    await repository.saveNote(
      buildNote(title: 'Baru', createdAt: DateTime(2026, 12, 22, 8)),
    );
    await repository.saveNote(
      buildNote(title: 'Tengah', createdAt: DateTime(2026, 12, 21, 8)),
    );

    final titles = repository.getAllNotes().map((note) => note.title).toList();

    expect(titles, ['Baru', 'Tengah', 'Lama']);
  });

  test('saveNote pada catatan lama memperbarui data tanpa duplikat', () async {
    final saved = await repository.saveNote(
      buildNote(title: 'Judul Lama', content: 'Isi lama'),
    );

    final updated = await repository.saveNote(
      saved.copyWith(title: 'Judul Baru', content: 'Isi baru'),
    );

    final notes = repository.getAllNotes();
    expect(notes, hasLength(1));
    expect(updated.id, saved.id);
    expect(notes.single.title, 'Judul Baru');
    expect(notes.single.content, 'Isi baru');
    expect(notes.single.createdAt, saved.createdAt);
    expect(notes.single.updatedAt.isAfter(saved.createdAt), isTrue);
  });

  test('deleteNote menghapus catatan berdasarkan id', () async {
    final first = await repository.saveNote(buildNote(title: 'Satu'));
    await repository.saveNote(buildNote(title: 'Dua'));

    await repository.deleteNote(first.id!);

    final notes = repository.getAllNotes();
    expect(notes, hasLength(1));
    expect(notes.single.title, 'Dua');
  });

  test('deleteAll mengosongkan seluruh catatan', () async {
    await repository.saveNote(buildNote(title: 'Satu'));
    await repository.saveNote(buildNote(title: 'Dua'));

    await repository.deleteAll();

    expect(repository.getAllNotes(), isEmpty);
  });

  test('data tetap tersimpan setelah box ditutup dan dibuka kembali', () async {
    await repository.saveNote(
      buildNote(title: 'Tetap Ada', content: 'Tersimpan di Hive'),
    );

    await box.close();

    final reopenedBox = await Hive.openBox<dynamic>(NotesRepository.boxName);
    final reopenedRepository = NotesRepository(reopenedBox);
    final notes = reopenedRepository.getAllNotes();

    expect(notes, hasLength(1));
    expect(notes.single.title, 'Tetap Ada');
    expect(notes.single.content, 'Tersimpan di Hive');
  });
}
