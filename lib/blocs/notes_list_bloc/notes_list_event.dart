import 'package:equatable/equatable.dart';

abstract class NotesListEvent extends Equatable {
  const NotesListEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotes extends NotesListEvent {
  const LoadNotes();
}

class DeleteNote extends NotesListEvent {
  final int id;

  const DeleteNote(this.id);

  @override
  List<Object?> get props => [id];
}
