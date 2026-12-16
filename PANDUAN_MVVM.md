# Cheat Sheet Aslab: Praktikum Flutter MVVM ("Catatan MVVM")

Pegangan cepat mengajar arsitektur **MVVM (Model - View - ViewModel)** tanpa database, tanpa package tambahan, dan 100% jalan di Chrome/Web.

---

## 1. Pembuka & Analogi MVVM (2 Menit)

Ucapkan di awal kelas untuk menjelaskan **kenapa** materi ini penting sebelum Project Akhir / UAS:
- **Masalah sebelumnya:** semua kode (data, fungsi tambah/hapus, `setState`, dan widget UI) numpuk di satu file `main.dart`. Kalau proyek membesar, kode cepat berantakan dan susah dicari bug-nya.
- **Solusi MVVM (analogi restoran):**
  - **Model (`models/note_model.dart`):** bahan/cetakan data (`id`, `title`, `body`).
  - **View (`views/note_view.dart`):** pelayan / tampilan layar. Cuma menampilkan data dan meneruskan klik tombol, **tidak boleh** mengutak-atik list data sendiri.
  - **ViewModel (`viewmodels/note_viewmodel.dart`):** koki / otak di tengah. Menyimpan state, menjalankan logika CRUD, lalu memberi tahu View saat data berubah.

---

## 2. Sketsa Papan Tulis (Alur Pergerakan MVVM)

Gambar diagram ini di papan tulis, lalu tunjukkan bahwa struktur folder di `lib/` sama persis dengan 3 kotak ini:

```text
+-----------------------+    (1) Klik tombol -> panggil method    +-----------------------------+
|  VIEW                 | --------------------------------------> |  VIEWMODEL                  |
|  views/note_view.dart |                                         |  viewmodels/note_viewmodel  |
|  (ListenableBuilder)  | <-------------------------------------- |  (extends ChangeNotifier)   |
+-----------------------+    (3) notifyListeners() -> UI update   +-----------------------------+
                                                                                 |
                                                                     (2) Kelola List<Note>
                                                                                 v
                                                                  +-----------------------------+
                                                                  |  MODEL                      |
                                                                  |  models/note_model.dart     |
                                                                  |  (id, title, body)          |
                                                                  +-----------------------------+
```

---

## 3. Setup Awal & Troubleshooting Lab

- **Tanpa install package apa pun!** `ChangeNotifier` dan `ListenableBuilder` sudah bawaan Flutter SDK.
- Langsung jalankan di Chrome seperti pertemuan sebelumnya:

```bash
flutter run -d chrome
```

**Error yang Sering Muncul di Lab & Solusinya:**
1. **Sudah klik Simpan/Hapus tapi layar tidak berubah:** praktikan lupa menulis `notifyListeners();` di akhir method ViewModel (`addNote`, `updateNote`, atau `deleteNote`).
2. **Error `Unsupported operation: Cannot add to an unmodifiable list`:** praktikan mencoba menulis `_viewModel.notes.add(...)` langsung di file View. Jadikan momen mengajar: *"Nah, error ini sengaja muncul karena View tidak boleh ubah data langsung, harus lewat method di ViewModel!"*
3. **Salah import `ChangeNotifier`:** cukup import `package:flutter/foundation.dart;` (bukan `material.dart`) agar ViewModel tetap bersih dari kode UI.

---

## 4. Urutan Live Coding di Proyektor

Ikuti urutan bawah ke atas supaya tidak muncul error merah saat mengetik:

1. **Buat `lib/models/note_model.dart`** (target ~3 menit)
   - Cuma 8 baris: class `Note` dengan `id`, `title`, `body`.
2. **Buat `lib/viewmodels/note_viewmodel.dart`** (target ~10 menit)
   - Tulis `extends ChangeNotifier`, `_notes`, getter `notes` & `totalNotes`, lalu 3 method: `addNote`, `updateNote`, `deleteNote` (masing-masing diakhiri `notifyListeners()`).
3. **Buat `lib/views/note_view.dart` & rapikan `lib/main.dart`** (target ~15 menit)
   - Bungkus `Scaffold` dengan `ListenableBuilder(listenable: _viewModel, ...)`.
   - Tunjukkan 1 dialog bersama (`_showNoteDialog`) yang memanggil `_viewModel.addNote` / `_viewModel.updateNote`.
   - Hubungkan `main.dart` ke `home: const NoteView()`.

---

## 5. Baris Penting yang Wajib Ditegaskan

- **`extends ChangeNotifier`**: memberi ViewModel kemampuan mengirim sinyal setiap kali data berubah.
- **`notifyListeners()`**: "bel" dari ViewModel ke View supaya layar di-render ulang. Di MVVM, ini menggantikan `setState()`.
- **`ListenableBuilder`**: widget bawaan Flutter yang mendengarkan ViewModel dan otomatis rebuild UI saat `notifyListeners()` terpanggil.
- **`List.unmodifiable(_notes)`**: membungkus list agar View hanya boleh **membaca** data, tidak bisa memodifikasi langsung.

---

## 6. Demo Penutup (Pembuktian Manfaat MVVM)

Lakukan 2 pembuktian cepat ini di depan proyektor:
1. Buka `lib/views/note_view.dart`, tekan **Ctrl+F** lalu cari `setState` -> hasilnya **0 (nol)!** Tunjukkan bahwa meskipun tanpa `setState`, angka total di `AppBar` (`Catatan MVVM (2)`) dan daftar kartu tetap berubah serentak saat Tambah, Edit, atau Hapus.
2. **Tantangan cepat 2 menit (opsional):** ubah urutan di `NoteViewModel.addNote` (dari `_notes.insert(0, ...)` menjadi `_notes.add(...)`), lalu tunjukkan bahwa kita **tidak perlu menyentuh 1 baris pun di file View** untuk mengubah perilaku aplikasi.
