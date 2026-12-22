import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/note_form_cubit/note_form_cubit.dart';

class NoteFormScreen extends StatefulWidget {
  static const String routeName = '/note-form';

  const NoteFormScreen({super.key});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    final state = context.read<NoteFormCubit>().state;
    _titleController = TextEditingController(text: state.title);
    _contentController = TextEditingController(text: state.content);
  }

  void _saveNote() {
    FocusScope.of(context).unfocus();
    context.read<NoteFormCubit>().save();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NoteFormCubit, NoteFormState>(
      listenWhen: (previous, current) => previous.saved != current.saved,
      listener: (context, state) {
        if (state.saved && Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        }
      },
      child: BlocBuilder<NoteFormCubit, NoteFormState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                state.isEditing ? 'Edit Catatan' : 'Buat Catatan Baru',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: IconButton(
                    key: const Key('saveNoteButton'),
                    tooltip: 'Simpan catatan',
                    onPressed: state.isSaving ? null : _saveNote,
                    icon: state.isSaving
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 28),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      key: const Key('titleField'),
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 80,
                      decoration: InputDecoration(
                        labelText: 'Judul catatan',
                        hintText: 'Contoh: Belanja Bulanan',
                        counterText: '',
                        prefixIcon: const Icon(Icons.title_rounded),
                        errorText: state.errorMessage,
                      ),
                      onChanged: context.read<NoteFormCubit>().updateTitle,
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: TextField(
                        key: const Key('contentField'),
                        controller: _contentController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        decoration: const InputDecoration(
                          labelText: 'Isi catatan',
                          hintText: 'Tulis catatanmu di sini...',
                          alignLabelWithHint: true,
                        ),
                        onChanged: context.read<NoteFormCubit>().updateContent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 14,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Catatan disimpan secara lokal di perangkat menggunakan Hive.',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
