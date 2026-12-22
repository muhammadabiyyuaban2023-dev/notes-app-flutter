# Notes App — Flutter + Provider

Aplikasi catatan sederhana yang dibangun dengan Flutter sebagai mini project praktikum. Pengguna dapat menambah, melihat, mengubah, menghapus, dan mencari catatan.

**Identitas**

- Nama: Carlos Bayu Fernando Gausa
- NIS: 14671 / 1773.063
- Kelas: XI PPLG 1
- Dikerjakan secara mandiri (tidak berkelompok)

## Fitur

- Menampilkan daftar catatan dengan `ListView.builder`
- Menambah catatan baru melalui form yang tervalidasi
- Mengedit catatan dengan mengetuk kartu atau tombol pensil
- Menghapus catatan dengan dialog konfirmasi
- Mencari catatan berdasarkan judul atau isi
- Empty state ketika belum ada catatan
- Notifikasi SnackBar setiap kali data berhasil diubah

## Teknologi yang Digunakan

- **Flutter 3.47.5** (stable) dan **Dart 3.13.4**
- **Provider** (`ChangeNotifier`, `ChangeNotifierProvider`, `context.watch`, `context.read`) untuk state management
- **Navigasi bernama** (`Navigator.pushNamed`, `routes`, `ModalRoute.settings.arguments`)
- **Material 3**

## Konsep yang Diterapkan

| Konsep | Implementasi |
| --- | --- |
| Stateless Widget | `MyApp` dan `NoteCard` |
| Stateful Widget | `HomePage` (pencarian) dan `AddNotePage` (form tambah/edit) |
| Navigasi & Routing | Rute `/` dan `/add-note` dengan argumen `Note` untuk edit |
| State Management | `NoteProvider` dengan `ChangeNotifier` |
| Operasi CRUD | `addNote`, `updateNote`, `deleteNote`, `notes` |

## Struktur Folder

```
lib/
├── main.dart
├── models/
│   └── note_model.dart
├── providers/
│   └── note_provider.dart
├── pages/
│   ├── home_page.dart
│   └── add_note_page.dart
└── widgets/
    └── note_card.dart
```

## Cara Menjalankan

```bash
flutter pub get
flutter test
flutter run
```

Pilih perangkat emulator Android atau Chrome ketika diminta. Aplikasi juga dapat dijalankan dengan `flutter run -d emulator-5554` atau `flutter run -d chrome`.

## Pengujian

- `flutter analyze` → **No issues found**
- `flutter test` → **9 dari 9 pengujian lulus**
  - 6 widget test: empty state, tambah catatan, validasi form, edit catatan, hapus dengan konfirmasi, pencarian
  - 3 unit test: `Note.toMap`/`fromMap`, `Note.copyWith`, dan operasi CRUD `NoteProvider`
