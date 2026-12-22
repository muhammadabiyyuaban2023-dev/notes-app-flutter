import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/note_form_cubit/note_form_cubit.dart';
import 'models/note.dart';
import 'repositories/notes_repository.dart';
import 'screens/note_form_screen.dart';
import 'screens/notes_list_screen.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case NotesListScreen.routeName:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const NotesListScreen(),
        );
      case NoteFormScreen.routeName:
        final note = settings.arguments is Note
            ? settings.arguments as Note
            : null;
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => BlocProvider(
            create: (_) => NoteFormCubit(
              context.read<NotesRepository>(),
              note: note,
            ),
            child: const NoteFormScreen(),
          ),
        );
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
            body: Center(
              child: Text('Rute "${settings.name}" tidak tersedia.'),
            ),
          ),
        );
    }
  }
}
