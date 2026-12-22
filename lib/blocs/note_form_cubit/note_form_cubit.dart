import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/note.dart';
import '../../repositories/notes_repository.dart';
import 'note_form_state.dart';

export 'note_form_state.dart';

class NoteFormCubit extends Cubit<NoteFormState> {
  final NotesRepository notesRepository;

  NoteFormCubit(this.notesRepository, {Note? note})
    : super(
        note == null ? NoteFormState.initial() : NoteFormState.fromNote(note),
      );

  void updateTitle(String title) {
    emit(state.copyWith(title: title, clearError: true));
  }

  void updateContent(String content) {
    emit(state.copyWith(content: content, clearError: true));
  }

  Future<void> save() async {
    if (state.isSaving) return;

    final title = state.title.trim();
    final content = state.content.trim();

    if (title.isEmpty) {
      emit(
        state.copyWith(errorMessage: 'Judul catatan tidak boleh kosong.'),
      );
      return;
    }

    emit(state.copyWith(isSaving: true, clearError: true));

    try {
      final now = DateTime.now();
      final note = Note(
        id: state.id,
        title: title,
        content: content,
        createdAt: state.isEditing ? (state.createdAt ?? now) : now,
        updatedAt: now,
      );

      await notesRepository.saveNote(note);
      emit(state.copyWith(isSaving: false, saved: true));
    } catch (_) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: 'Catatan gagal disimpan. Silakan coba lagi.',
        ),
      );
    }
  }
}
