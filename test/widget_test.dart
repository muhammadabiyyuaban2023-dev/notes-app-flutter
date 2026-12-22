import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_notes/main.dart';

Future<void> _openAddForm(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('addNoteButton')));
  await tester.pumpAndSettle();
}

Future<void> _fillForm(
  WidgetTester tester, {
  required String title,
  required String content,
}) async {
  await tester.enterText(find.byKey(const Key('titleField')), title);
  await tester.enterText(find.byKey(const Key('contentField')), content);
}

Future<void> _addNote(
  WidgetTester tester, {
  required String title,
  required String content,
}) async {
  await _openAddForm(tester);
  await _fillForm(tester, title: title, content: content);
  await tester.tap(find.byKey(const Key('saveButton')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menampilkan empty state saat belum ada catatan', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Catatan Saya'), findsOneWidget);
    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.text('Catatan Baru'), findsOneWidget);
  });

  testWidgets('menambah catatan baru melalui form', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _openAddForm(tester);
    expect(find.text('Tambah Catatan'), findsOneWidget);

    await _fillForm(
      tester,
      title: 'Belanja Bulanan',
      content: 'Beras, telur, minyak goreng, dan sayuran.',
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Belanja Bulanan'), findsOneWidget);
    expect(find.text('Beras, telur, minyak goreng, dan sayuran.'), findsOneWidget);
    expect(find.text('1 catatan'), findsOneWidget);
    expect(find.text('Catatan berhasil ditambahkan'), findsOneWidget);
  });

  testWidgets('menampilkan pesan validasi saat form kosong', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _openAddForm(tester);
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Judul tidak boleh kosong'), findsOneWidget);
    expect(find.text('Isi catatan tidak boleh kosong'), findsOneWidget);
    expect(find.text('Tambah Catatan'), findsOneWidget);
  });

  testWidgets('mengedit catatan lewat halaman edit', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _addNote(
      tester,
      title: 'Belanja Bulanan',
      content: 'Beras, telur, minyak goreng.',
    );

    await tester.tap(find.byKey(const Key('editButton')));
    await tester.pumpAndSettle();

    expect(find.text('Edit Catatan'), findsOneWidget);
    expect(find.text('Belanja Bulanan'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('titleField')),
      'Belanja Mingguan',
    );
    await tester.enterText(
      find.byKey(const Key('contentField')),
      'Beras, telur, minyak goreng, dan buah.',
    );
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Belanja Mingguan'), findsOneWidget);
    expect(find.text('Belanja Bulanan'), findsNothing);
    expect(
      find.text('Beras, telur, minyak goreng, dan buah.'),
      findsOneWidget,
    );
    expect(find.text('1 catatan'), findsOneWidget);
    expect(find.text('Catatan berhasil diperbarui'), findsOneWidget);
  });

  testWidgets('menghapus catatan dengan dialog konfirmasi', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _addNote(
      tester,
      title: 'Catatan Sementara',
      content: 'Akan dihapus setelah konfirmasi.',
    );

    await tester.tap(find.byKey(const Key('deleteButton')));
    await tester.pumpAndSettle();
    expect(find.text('Hapus catatan?'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan Sementara'), findsOneWidget);

    await tester.tap(find.byKey(const Key('deleteButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDeleteButton')));
    await tester.pumpAndSettle();

    expect(find.text('Catatan Sementara'), findsNothing);
    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.text('Catatan "Catatan Sementara" dihapus'), findsOneWidget);
  });

  testWidgets('pencarian menyaring daftar catatan', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await _addNote(
      tester,
      title: 'Resep Kue',
      content: 'Tepung, gula, telur, dan mentega.',
    );
    await _addNote(
      tester,
      title: 'Belanja Bulanan',
      content: 'Beras, telur, minyak goreng, dan sayuran.',
    );

    expect(find.text('2 catatan'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('searchField')), 'resep');
    await tester.pumpAndSettle();

    expect(find.text('1 dari 2 catatan'), findsOneWidget);
    expect(find.text('Resep Kue'), findsOneWidget);
    expect(find.text('Belanja Bulanan'), findsNothing);

    await tester.enterText(find.byKey(const Key('searchField')), 'tidak ada');
    await tester.pumpAndSettle();
    expect(find.text('Catatan tidak ditemukan'), findsOneWidget);

    await tester.tap(find.text('Tampilkan semua catatan'));
    await tester.pumpAndSettle();
    expect(find.text('2 catatan'), findsOneWidget);
    expect(find.text('Resep Kue'), findsOneWidget);
    expect(find.text('Belanja Bulanan'), findsOneWidget);
  });
}
