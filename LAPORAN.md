# Laporan Pengerjaan — Implementasi Hive/SQLite di Notes App

## Identitas

- **Nama:** Carlos Bayu Fernando Gausa
- **NIS:** 14671 / 1773.063
- **Kelas:** XI PPLG 1
- **Mata Pelajaran:** Informatika — Pemrograman Mobile
- **Tanggal:** 22 Desember 2026
- **Status pengerjaan:** mandiri (tidak berkelompok)

## Pembagian Tugas

Tugas ini dirancang untuk dua siswa. Karena dikerjakan sendiri, kedua peran dikerjakan secara bergantian:

| Peran | Tanggung Jawab | Status |
| --- | --- | --- |
| Siswa 1 | Model `Note`, `NotesRepository` dengan Hive, `NotesListBloc` (event/state), pengujian unit & bloc | Selesai |
| Siswa 2 | `NoteFormCubit`, `NotesListScreen`, `NoteFormScreen`, routing, integrasi, widget test, dokumentasi | Selesai |

## Repository GitHub

https://github.com/muhammadabiyyuaban2023-dev/notes-app-flutter/tree/hive-bloc

## Teknologi

- Flutter 3.47.5 (stable) dan Dart 3.13.4
- `flutter_bloc` 8.1.6 (`bloc` 8.1.4) untuk state management
- `hive` 2.2.3 dan `hive_flutter` 1.1.0 untuk penyimpanan lokal
- `equatable` 2.1.0 untuk membandingkan state
- Material 3

## Ringkasan Implementasi

1. Model `Note` menyimpan `id`, `title`, `content`, `createdAt`, dan `updatedAt`, dilengkapi `toMap()`, `fromMap()`, dan `copyWith()`.
2. `NotesRepository` membuka Hive box bernama `notesBox` dan menyediakan `getAllNotes()`, `saveNote()`, `deleteNote()`, serta `deleteAll()`.
3. `NotesListBloc` menangani event `LoadNotes` dan `DeleteNote` dengan state `NotesListLoading`, `NotesListLoaded`, dan `NotesListError`.
4. `NoteFormCubit` menyimpan state form (`NoteFormState`), memvalidasi judul, lalu menyimpan catatan baru atau memperbarui catatan lama.
5. `NotesListScreen` (StatelessWidget) menampilkan daftar dengan `BlocBuilder`, empty state, dan tombol tambah.
6. `NoteFormScreen` (StatefulWidget) mengelola `TextEditingController`, menampilkan data lama saat edit, dan memakai `BlocListener` untuk menutup halaman setelah tersimpan.
7. Navigasi memakai rute bernama `/` dan `/note-form` melalui `AppRouter.onGenerateRoute`, dengan argumen `Note` dan hasil `bool`.
8. Semua data tersimpan di `/data/user/0/com.carlosbpn.notes_app/app_flutter/notesbox.hive` dan tetap ada setelah aplikasi ditutup paksa.

## Hasil Pengujian

- `flutter analyze` → **No issues found**
- `flutter test` → **27 pengujian lulus**
  - 5 unit test model `Note`
  - 6 unit test `NotesRepository` (termasuk persistensi Hive)
  - 3 bloc test `NotesListBloc`
  - 7 cubit test `NoteFormCubit`
  - 6 widget test untuk alur UI (empty state, tambah, validasi, edit, hapus)
- Pengujian manual di emulator Android 11:
  - Aplikasi pertama dibuka menampilkan “Belum ada catatan”.
  - Menambah catatan “Belanja Bulanan” → tersimpan dan muncul di daftar.
  - Menambah dua catatan lain → daftar menjadi 3 catatan.
  - Mengedit “Jadwal Belajar Mingguan” → isi bertambah “dan Jumat olahraga”.
  - Menghapus “Resep Kue Lapis” melalui dialog konfirmasi → sisa 2 catatan.
  - Menutup paksa dan membuka kembali aplikasi → 2 catatan tetap ada.

## Kendala dan Solusi

| No | Kendala | Solusi |
| :---: | --- | --- |
| 1 | Kode contoh pada tutorial memiliki beberapa kesalahan: `titel`, `hife_flutter`, `copyWith` yang belum ada, serta file `part` yang belum lengkap. | Memperbaiki seluruh typo, menambahkan `copyWith` dan `Equatable` pada `Note`, memisahkan `event`/`state` ke file sendiri, serta melengkapi inisialisasi Hive di `main.dart`. |
| 2 | Menyimpan `Map<String, dynamic>` ke `Box<Map>` berisiko menimbulkan masalah tipe saat data dibaca kembali. | Menggunakan `Box<dynamic>` dan mengubah nilai menjadi `Map<String, dynamic>` sebelum parsing di `NotesRepository.getAllNotes()`. |
| 3 | Saat mengedit, memanggil `getAllNotes()` atau mengisi controller di dalam `build()` dapat menimpa teks pengguna. | Mengisi `TextEditingController` sekali di `initState()` dari state `NoteFormCubit`, dan memindahkan logika simpan ke cubit. |
| 4 | Widget test dengan Hive asli sempat menggantung karena operasi tulis file berjalan di zona fake-async milik `testWidgets`. | Memakai `InMemoryNotesRepository` khusus untuk widget test, sedangkan persistensi Hive diuji pada `notes_repository_test.dart` dengan `Hive.init` dan penutupan/pembukaan ulang box. |
| 5 | Input teks melalui `adb shell input text` sering terpotong pada kalimat panjang karena emulator lambat. | Mengetik per kata dengan spasi `%s`, menambahkan jeda, lalu memeriksa hasil lewat screenshot sebelum menyimpan. |
| 6 | Aplikasi debug menampilkan layar putih sekitar 10–25 detik pada peluncuran pertama. | Menunggu frame pertama selesai dirender sebelum mengambil screenshot; tidak ada error pada `adb logcat`. |
| 7 | Tugas dirancang untuk dua anggota kelompok. | Seluruh peran dikerjakan secara mandiri dengan pembagian tahap yang tetap terstruktur. |

## Kesimpulan

Melalui tugas ini saya memahami cara menghubungkan state management BLoC dengan penyimpanan lokal Hive. `NotesListBloc` memisahkan logika daftar catatan dari UI, sedangkan `NoteFormCubit` mengatur state form beserta validasinya. Model `Note` dengan `toMap()` dan `fromMap()` membuat data mudah disimpan ke Hive dan dibaca kembali. Saya juga belajar bahwa data yang disimpan di Hive tetap ada setelah aplikasi ditutup paksa, sehingga aplikasi benar-benar berfungsi offline. Pengujian unit, bloc, cubit, dan widget membantu memastikan seluruh fitur CRUD berjalan sebelum diuji di emulator.
