import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/notes_list_bloc/notes_list_bloc.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import 'note_form_screen.dart';

class NotesListScreen extends StatelessWidget {
  static const String routeName = '/';

  const NotesListScreen({super.key});

  Future<void> _openNoteForm(BuildContext context, {Note? note}) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed(NoteFormScreen.routeName, arguments: note);

    if (saved == true && context.mounted) {
      context.read<NotesListBloc>().add(const LoadNotes());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              note == null
                  ? 'Catatan berhasil ditambahkan.'
                  : 'Catatan berhasil diperbarui.',
            ),
          ),
        );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Note note) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.delete_outline_rounded,
            color: Theme.of(context).colorScheme.error,
          ),
          title: const Text('Hapus catatan?'),
          content: Text(
            'Catatan "${note.title}" akan dihapus permanen dan tidak dapat dikembalikan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && context.mounted) {
      context.read<NotesListBloc>().add(DeleteNote(note.id!));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Catatan "${note.title}" telah dihapus.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: BlocBuilder<NotesListBloc, NotesListState>(
          builder: (context, state) {
            final count = state is NotesListLoaded
                ? state.notes.length
                : null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Catatan Saya',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                if (count != null)
                  Text(
                    '$count catatan tersimpan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onPrimary.withValues(
                        alpha: 0.85,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      body: BlocBuilder<NotesListBloc, NotesListState>(
        builder: (context, state) {
          if (state is NotesListLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is NotesListError) {
            return _ErrorView(
              message: state.message,
              onRetry: () => context.read<NotesListBloc>().add(
                const LoadNotes(),
              ),
            );
          }

          if (state is NotesListLoaded) {
            if (state.notes.isEmpty) {
              return const _EmptyView();
            }

            return ListView.builder(
              key: const Key('notesList'),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 104),
              itemCount: state.notes.length,
              itemBuilder: (context, index) {
                final note = state.notes[index];
                return NoteCard(
                  note: note,
                  onEdit: () => _openNoteForm(context, note: note),
                  onDelete: () => _confirmDelete(context, note),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addNoteButton'),
        onPressed: () => _openNoteForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Catatan'),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.sticky_note_2_outlined,
                size: 46,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Belum ada catatan',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai catat ide, tugas, atau agenda pentingmu.\nKetuk tombol Tambah Catatan untuk membuat catatan pertama.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
