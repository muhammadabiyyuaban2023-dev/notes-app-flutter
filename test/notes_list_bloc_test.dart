import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:notes_app/blocs/notes_list_bloc/notes_list_bloc.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/repositories/notes_repository.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> box;
  late NotesRepository repository;

  Note buildNote(String title, {required DateTime createdAt}) {
    return Note(
      title: title,
      content: 'Isi $title',
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('notes_app_bloc_test_');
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

  test('LoadNotes memancarkan Loading lalu Loaded dengan data Hive', () async {
    await repository.saveNote(
      buildNote('Belanja Bulanan', createdAt: DateTime(2026, 12, 22, 8)),
    );

    final bloc = NotesListBloc(repository);
    final expectedStates = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<NotesListLoading>(),
        isA<NotesListLoaded>().having(
          (state) => state.notes.length,
          'jumlah catatan',
          1,
        ),
      ]),
    );

    bloc.add(const LoadNotes());
    await expectedStates;

    await bloc.close();
  });

  test('DeleteNote menghapus catatan dan memancarkan daftar terbaru', () async {
    final first = await repository.saveNote(
      buildNote('Catatan Pertama', createdAt: DateTime(2026, 12, 21, 8)),
    );
    final second = await repository.saveNote(
      buildNote('Catatan Kedua', createdAt: DateTime(2026, 12, 22, 8)),
    );

    final bloc = NotesListBloc(repository);
    final loadedFuture = bloc.stream.firstWhere((s) => s is NotesListLoaded);
    bloc.add(const LoadNotes());
    final loaded = await loadedFuture as NotesListLoaded;
    expect(loaded.notes, hasLength(2));

    final afterDeleteFuture = bloc.stream.firstWhere(
      (s) => s is NotesListLoaded,
    );
    bloc.add(DeleteNote(first.id!));
    final afterDelete = await afterDeleteFuture as NotesListLoaded;

    expect(afterDelete.notes, hasLength(1));
    expect(afterDelete.notes.single.id, second.id);

    await bloc.close();
  });

  test('LoadNotes saat box kosong memancarkan daftar kosong', () async {
    final bloc = NotesListBloc(repository);
    final loadedFuture = bloc.stream.firstWhere((s) => s is NotesListLoaded);
    bloc.add(const LoadNotes());
    final loaded = await loadedFuture as NotesListLoaded;

    expect(loaded.notes, isEmpty);

    await bloc.close();
  });
}
