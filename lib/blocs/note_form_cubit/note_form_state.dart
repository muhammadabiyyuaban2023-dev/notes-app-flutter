import 'package:equatable/equatable.dart';

import '../../models/note.dart';

class NoteFormState extends Equatable {
  final int? id;
  final String title;
  final String content;
  final DateTime? createdAt;
  final bool isEditing;
  final bool isSaving;
  final bool saved;
  final String? errorMessage;

  const NoteFormState({
    this.id,
    this.title = '',
    this.content = '',
    this.createdAt,
    this.isEditing = false,
    this.isSaving = false,
    this.saved = false,
    this.errorMessage,
  });

  factory NoteFormState.initial() => const NoteFormState();

  factory NoteFormState.fromNote(Note note) {
    return NoteFormState(
      id: note.id,
      title: note.title,
      content: note.content,
      createdAt: note.createdAt,
      isEditing: true,
    );
  }

  NoteFormState copyWith({
    String? title,
    String? content,
    bool? isSaving,
    bool? saved,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NoteFormState(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt,
      isEditing: isEditing,
      isSaving: isSaving ?? this.isSaving,
      saved: saved ?? this.saved,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    content,
    createdAt,
    isEditing,
    isSaving,
    saved,
    errorMessage,
  ];
}
