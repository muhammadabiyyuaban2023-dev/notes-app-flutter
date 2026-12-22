import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/notes_repository.dart';
import 'notes_list_event.dart';
import 'notes_list_state.dart';

export 'notes_list_event.dart';
export 'notes_list_state.dart';

class NotesListBloc extends Bloc<NotesListEvent, NotesListState> {
  final NotesRepository notesRepository;

  NotesListBloc(this.notesRepository) : super(const NotesListLoading()) {
    on<LoadNotes>(_onLoadNotes);
    on<DeleteNote>(_onDeleteNote);
  }

  Future<void> _onLoadNotes(
    LoadNotes event,
    Emitter<NotesListState> emit,
  ) async {
    emit(const NotesListLoading());

    try {
      emit(NotesListLoaded(notesRepository.getAllNotes()));
    } catch (_) {
      emit(const NotesListError('Gagal memuat catatan. Silakan coba lagi.'));
    }
  }

  Future<void> _onDeleteNote(
    DeleteNote event,
    Emitter<NotesListState> emit,
  ) async {
    try {
      await notesRepository.deleteNote(event.id);
      emit(NotesListLoaded(notesRepository.getAllNotes()));
    } catch (_) {
      emit(const NotesListError('Gagal menghapus catatan. Silakan coba lagi.'));
    }
  }
}
