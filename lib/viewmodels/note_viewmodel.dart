import 'package:flutter/foundation.dart';
import '../models/note_model.dart';

// VIEWMODEL: menyimpan state data dan seluruh logika CRUD (tanpa kode UI)
class NoteViewModel extends ChangeNotifier {
  final List<Note> _notes = [];
  int _nextId = 1;

  // Getter baca-saja agar View tidak mengubah list secara langsung
  List<Note> get notes => List.unmodifiable(_notes);

  // Getter turunan: otomatis ikut terupdate saat notifyListeners() dipanggil
  int get totalNotes => _notes.length;

  // CREATE: tambah catatan baru di urutan paling atas
  void addNote(String title, String body) {
    _notes.insert(0, Note(id: _nextId++, title: title, body: body));
    notifyListeners();
  }

  // UPDATE: ubah catatan berdasarkan id lalu beri tahu View
  void updateNote(int id, String title, String body) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;

    _notes[index] = Note(id: id, title: title, body: body);
    notifyListeners();
  }

  // DELETE: hapus catatan berdasarkan id lalu beri tahu View
  void deleteNote(int id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }
}
