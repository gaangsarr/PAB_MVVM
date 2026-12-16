import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../viewmodels/note_viewmodel.dart';

// VIEW: murni tampilan UI, tanpa logika CRUD dan tanpa setState()
class NoteView extends StatefulWidget {
  const NoteView({super.key});

  @override
  State<NoteView> createState() => _NoteViewState();
}

class _NoteViewState extends State<NoteView> {
  final _viewModel = NoteViewModel();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _viewModel.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  // Buka 1 dialog bersama untuk Tambah (note == null) dan Edit (note != null)
  void _showNoteDialog({Note? note}) {
    _titleController.text = note?.title ?? '';
    _bodyController.text = note?.body ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(note == null ? 'Tambah Catatan' : 'Edit Catatan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(labelText: 'Isi Catatan'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final title = _titleController.text.trim();
              final body = _bodyController.text.trim();

              // Validasi ringan: judul tidak boleh kosong
              if (title.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Judul catatan wajib diisi'),
                  ),
                );
                return;
              }

              // Kirim aksi ke ViewModel (View tidak mengutak-atik List sendiri)
              if (note == null) {
                _viewModel.addNote(title, body);
              } else {
                _viewModel.updateNote(note.id, title, body);
              }

              Navigator.pop(dialogContext);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder otomatis menggambar ulang UI saat notifyListeners() dipanggil
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final notes = _viewModel.notes;

        return Scaffold(
          appBar: AppBar(
            title: Text('Catatan MVVM (${_viewModel.totalNotes})'),
            backgroundColor: const Color(0xFF0F766E),
            foregroundColor: Colors.white,
          ),
          body: notes.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada catatan. Tekan tombol + untuk menambah.',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return Card(
                      elevation: 0,
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      child: ListTile(
                        title: Text(
                          note.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        subtitle: note.body.isEmpty
                            ? null
                            : Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  note.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit catatan',
                              icon: const Icon(
                                Icons.edit,
                                color: Color(0xFF0F766E),
                              ),
                              onPressed: () => _showNoteDialog(note: note),
                            ),
                            IconButton(
                              tooltip: 'Hapus catatan',
                              icon: const Icon(
                                Icons.delete,
                                color: Color(0xFFB91C1C),
                              ),
                              onPressed: () => _viewModel.deleteNote(note.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showNoteDialog(),
            tooltip: 'Tambah Catatan',
            backgroundColor: const Color(0xFF0F766E),
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
