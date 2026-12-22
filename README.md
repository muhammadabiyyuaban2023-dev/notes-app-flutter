# Notes App — Flutter + BLoC + Hive

Aplikasi catatan sederhana yang dibangun dengan Flutter untuk tugas **Implementasi Hive/SQLite di Notes App**. Pengguna dapat melihat, menambah, mengedit, dan menghapus catatan; seluruh data disimpan secara lokal di perangkat menggunakan **Hive** sehingga tetap ada setelah aplikasi ditutup.

**Repository GitHub:** https://github.com/muhammadabiyyuaban2023-dev/notes-app-flutter/tree/hive-bloc

**Identitas**

- Nama: Carlos Bayu Fernando Gausa
- NIS: 14671 / 1773.063
- Kelas: XI PPLG 1
- Mata Pelajaran: Informatika — Pemrograman Mobile
- Dikerjakan secara mandiri (tidak berkelompok)

## Fitur

- Menampilkan daftar catatan dari Hive, diurutkan dari yang terbaru.
- Menambah catatan baru melalui form dengan validasi judul wajib diisi.
- Mengedit catatan; form otomatis terisi dengan data lama.
- Menghapus catatan dengan dialog konfirmasi agar tidak salah hapus.
- Menyimpan data secara offline dan permanen dengan Hive (`Box` bernama `notesBox`).
- Empty state ketika belum ada catatan.
- SnackBar untuk setiap aksi berhasil (tambah, edit, hapus).
- Indikator proses saat catatan sedang disimpan.
- Data tetap tersimpan setelah aplikasi ditutup paksa dan dibuka kembali.

## Teknologi

| Komponen | Versi / Keterangan |
| --- | --- |
| Flutter SDK | 3.47.5 (stable) |
| Dart | 3.13.4 |
| State management | `flutter_bloc` 8.1.6 (`bloc` 8.1.4) — BLoC & Cubit |
| Penyimpanan lokal | `hive` 2.2.3, `hive_flutter` 1.1.0 |
| Pembanding state | `equatable` 2.1.0 |
| Material | Material 3 |

## Konsep yang Diterapkan

| Tujuan Pembelajaran | Implementasi |
| --- | --- |
| Stateless & Stateful Widget | `NotesListScreen` dan `NoteCard` adalah `StatelessWidget`; `NoteFormScreen` adalah `StatefulWidget` karena mengelola `TextEditingController` dan fokus input. |
| Manajemen State BLoC | `NotesListBloc` menangani daftar catatan (event `LoadNotes`, `DeleteNote`; state `Loading`, `Loaded`, `Error`). `NoteFormCubit` menangani state form (`NoteFormState`). |
| Penyimpanan Lokal | `NotesRepository` membungkus Hive `Box<dynamic>` bernama `notesBox`, memakai `Note.toMap()` dan `Note.fromMap()`. |
| Navigasi | Routing bernama melalui `AppRouter.onGenerateRoute`: rute `/` (daftar) dan `/note-form` (form). Data `Note` dikirim sebagai argumen, hasil simpan dikembalikan sebagai `bool`. |
| Kontrol Versi | Proyek dikelola dengan Git dan riwayat commit yang menjelaskan tiap tahap pengerjaan. |

## Arsitektur

```text
lib/
├── main.dart                              ← inisialisasi Hive, dependency injection, MaterialApp
├── app_router.dart                        ← onGenerateRoute + BlocProvider per rute form
├── models/
│   └── note.dart                          ← model Note (Equatable, toMap, fromMap, copyWith)
├── repositories/
│   └── notes_repository.dart              ← CRUD ke Hive Box "notesBox"
├── blocs/
│   ├── notes_list_bloc/
│   │   ├── notes_list_bloc.dart           ← Bloc daftar catatan
│   │   ├── notes_list_event.dart          ← LoadNotes, DeleteNote
│   │   └── notes_list_state.dart          ← Loading, Loaded, Error
│   └── note_form_cubit/
│       ├── note_form_cubit.dart           ← logika form + validasi + simpan
│       └── note_form_state.dart           ← state form (title, content, saved, error)
├── screens/
│   ├── notes_list_screen.dart             ← halaman daftar catatan (StatelessWidget)
│   └── note_form_screen.dart              ← halaman tambah/edit (StatefulWidget)
├── widgets/
│   └── note_card.dart                     ← kartu catatan (StatelessWidget)
└── utils/
    └── date_formatter.dart                ← format tanggal Indonesia
```

Alur data:

```text
UI (NotesListScreen / NoteFormScreen)
        │  context.read<...>().add(event) / cubit.save()
        ▼
Bloc / Cubit (NotesListBloc / NoteFormCubit)
        │  memanggil method repository
        ▼
NotesRepository
        │  Box.put / Box.add / Box.delete / Box.values
        ▼
Hive  →  notesbox.hive (penyimpanan lokal perangkat)
        │  perubahan state dipancarkan kembali
        ▼
BlocBuilder / BlocListener → UI diperbarui
```

## Screenshot

Semua screenshot diambil langsung dari emulator Android (Pixel 4, Android 11/API 30, 1080×2280 px) menggunakan `adb exec-out screencap -p`.

| | |
| :---: | :---: |
| <img src="screenshots/01_home_kosong.png" width="240"><br>**1.** Empty state awal | <img src="screenshots/02_form_tambah.png" width="240"><br>**2.** Form tambah catatan |
| <img src="screenshots/03_home_daftar_catatan.png" width="240"><br>**3.** Daftar 3 catatan dari Hive | <img src="screenshots/04_form_edit.png" width="240"><br>**4.** Form edit terisi otomatis |
| <img src="screenshots/05_home_setelah_edit.png" width="240"><br>**5.** Daftar setelah edit | <img src="screenshots/06_konfirmasi_hapus.png" width="240"><br>**6.** Dialog konfirmasi hapus |
| <img src="screenshots/07_home_setelah_hapus.png" width="240"><br>**7.** Daftar setelah hapus | <img src="screenshots/08_persistensi_setelah_restart.png" width="240"><br>**8.** Data tetap ada setelah restart |
| <img src="screenshots/09_validasi_judul_kosong.png" width="240"><br>**9.** Validasi judul kosong | |

## Cara Menjalankan

```bash
flutter pub get
flutter test
flutter run
```

Pilih emulator Android atau Chrome saat diminta. Contoh untuk emulator:

```bash
flutter run -d emulator-5554
```

Membangun APK debug dan memasangnya ke emulator:

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.carlosbpn.notes_app/.MainActivity
```

## Pengujian

```bash
flutter analyze   # No issues found
flutter test      # 27 tests passed
```

Rincian 27 pengujian:

| File | Jumlah | Cakupan |
| --- | :---: | --- |
| `test/note_test.dart` | 5 | `toMap`, `fromMap`, `copyWith`, default field, equality |
| `test/notes_repository_test.dart` | 6 | simpan baru, urutan terbaru, update tanpa duplikat, hapus, hapus semua, persistensi setelah box ditutup-buka |
| `test/notes_list_bloc_test.dart` | 3 | event `LoadNotes` & `DeleteNote`, state `Loading`/`Loaded`, daftar kosong |
| `test/note_form_cubit_test.dart` | 7 | state awal, mode edit, update field, validasi judul, simpan baru/edit, hapus pesan error |
| `test/widget_test.dart` | 6 | empty state, data tersimpan tampil, tambah, validasi, edit, hapus dengan konfirmasi |

## Bukti Penyimpanan Lokal

- Hive diinisialisasi di `main()` dengan `Hive.initFlutter()` lalu `Hive.openBox('notesBox')`.
- Setelah aplikasi ditutup paksa (`adb shell am force-stop com.carlosbpn.notes_app`) dan dibuka kembali, kedua catatan tetap tampil (lihat screenshot 8).
- Berkas database berada di penyimpanan aplikasi:

```text
/data/user/0/com.carlosbpn.notes_app/app_flutter/notesbox.hive
```

## Pembagian Peran (Dikerjakan Mandiri)

| Peran | Tanggung Jawab |
| --- | --- |
| Siswa 1 | Model `Note`, `NotesRepository` (Hive), `NotesListBloc` beserta event/state. |
| Siswa 2 | `NoteFormCubit`, `NotesListScreen`, `NoteFormScreen`, routing, integrasi, pengujian, dan dokumentasi. |

Karena tugas ini dikerjakan sendiri, kedua peran di atas dikerjakan secara bergantian oleh penulis. Penjelasan lebih lanjut ada di [LAPORAN.md](LAPORAN.md).

## Catatan

- Lingkungan pengembangan: Linux, Flutter 3.47.5 stable, Dart 3.13.4, VS Code.
- Perangkat uji: emulator Android `PPLG_Praktikum_Emulator` (profil Pixel 4, Android 11/API 30, x86_64, 1080×2280 px, 440 dpi).
- Tugas asli dirancang untuk dua anggota kelompok; karena dikerjakan mandiri, seluruh peran diselesaikan satu orang.
