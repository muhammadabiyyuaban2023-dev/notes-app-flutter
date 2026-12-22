import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notes_app/blocs/note_form_cubit/note_form_cubit.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/repositories/notes_repository.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> box;
  late NotesRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('notes_app_cubit_test_');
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

  test('state awal untuk catatan baru bernilai kosong', () {
    final cubit = NoteFormCubit(repository);
    addTearDown(cubit.close);

    expect(cubit.state.title, isEmpty);
    expect(cubit.state.content, isEmpty);
    expect(cubit.state.isEditing, isFalse);
    expect(cubit.state.saved, isFalse);
    expect(cubit.state.errorMessage, isNull);
  });

  test('NoteFormCubit dengan argumen note mengisi state untuk mode edit', () {
    final note = Note(
      id: 3,
      title: 'Jadwal Belajar',
      content: 'Matematika dan Informatika',
      createdAt: DateTime(2026, 12, 22, 8),
      updatedAt: DateTime(2026, 12, 22, 8),
    );

    final cubit = NoteFormCubit(repository, note: note);
    addTearDown(cubit.close);

    expect(cubit.state.isEditing, isTrue);
    expect(cubit.state.id, 3);
    expect(cubit.state.title, note.title);
    expect(cubit.state.content, note.content);
    expect(cubit.state.createdAt, note.createdAt);
  });

  test('updateTitle dan updateContent mengubah state', () {
    final cubit = NoteFormCubit(repository);
    addTearDown(cubit.close);

    cubit.updateTitle('Belanja Bulanan');
    cubit.updateContent('Beli beras dan telur');

    expect(cubit.state.title, 'Belanja Bulanan');
    expect(cubit.state.content, 'Beli beras dan telur');
  });

  test('save dengan judul kosong menampilkan pesan error', () async {
    final cubit = NoteFormCubit(repository);
    addTearDown(cubit.close);

    cubit.updateContent('Isi tanpa judul');
    await cubit.save();

    expect(cubit.state.errorMessage, 'Judul catatan tidak boleh kosong.');
    expect(cubit.state.saved, isFalse);
    expect(repository.getAllNotes(), isEmpty);
  });

  test('save catatan baru memangkas spasi dan menyimpan ke Hive', () async {
    final cubit = NoteFormCubit(repository);
    addTearDown(cubit.close);

    cubit.updateTitle('  Belanja Bulanan  ');
    cubit.updateContent('  Beli beras, telur, sayur.  ');
    await cubit.save();

    expect(cubit.state.saved, isTrue);
    expect(cubit.state.errorMessage, isNull);

    final notes = repository.getAllNotes();
    expect(notes, hasLength(1));
    expect(notes.single.id, isNotNull);
    expect(notes.single.title, 'Belanja Bulanan');
    expect(notes.single.content, 'Beli beras, telur, sayur.');
  });

  test('save pada mode edit memperbarui catatan yang sama', () async {
    final original = await repository.saveNote(
      Note(
        title: 'Judul Lama',
        content: 'Isi lama',
        createdAt: DateTime(2026, 12, 20, 9),
        updatedAt: DateTime(2026, 12, 20, 9),
      ),
    );

    final cubit = NoteFormCubit(repository, note: original);
    addTearDown(cubit.close);

    cubit.updateTitle('Judul Baru');
    cubit.updateContent('Isi baru');
    await cubit.save();

    final notes = repository.getAllNotes();
    expect(notes, hasLength(1));
    expect(notes.single.id, original.id);
    expect(notes.single.title, 'Judul Baru');
    expect(notes.single.content, 'Isi baru');
    expect(notes.single.createdAt, original.createdAt);
  });

  test('mengubah judul setelah error menghapus pesan error', () async {
    final cubit = NoteFormCubit(repository);
    addTearDown(cubit.close);

    await cubit.save();
    expect(cubit.state.errorMessage, isNotNull);

    cubit.updateTitle('Sudah Ada Judul');

    expect(cubit.state.errorMessage, isNull);
  });
}
