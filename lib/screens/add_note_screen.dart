import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? existingNote;
  const AddNoteScreen({super.key, this.existingNote});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  NoteCategory _selectedCategory = NoteCategory.note;

  @override
  void initState() {
    super.initState();
    if (widget.existingNote != null) {
      _titleController.text = widget.existingNote!.title;
      _contentController.text = widget.existingNote!.content;
      _selectedCategory = widget.existingNote!.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Başlık boş olamaz!')),
      );
      return;
    }

    final box = Hive.box<Note>('notes');
    final now = DateTime.now();

    if (widget.existingNote != null) {
      widget.existingNote!
        ..title = _titleController.text.trim()
        ..content = _contentController.text.trim()
        ..category = _selectedCategory
        ..updatedAt = now;
      widget.existingNote!.save();
    } else {
      final note = Note(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        category: _selectedCategory,
        createdAt: now,
        updatedAt: now,
      );
      box.add(note);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingNote != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Notu Düzenle' : 'Yeni Not'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Kategori seçici
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: NoteCategory.values.map((cat) {
                  final selected = _selectedCategory == cat;
                  final note = Note(
                    id: '', title: '', content: '',
                    category: cat,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? note.categoryColor : note.categoryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: note.categoryColor),
                      ),
                      child: Text(
                        '${note.categoryEmoji} ${note.categoryName}',
                        style: TextStyle(
                          color: selected ? Colors.white : note.categoryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Başlık...',
                border: InputBorder.none,
              ),
            ),
            const Divider(),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                style: TextStyle(
                  fontFamily: _selectedCategory == NoteCategory.code ? 'monospace' : null,
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  hintText: _selectedCategory == NoteCategory.code
                      ? '// Kodunu buraya yaz...'
                      : _selectedCategory == NoteCategory.link
                      ? 'https://...'
                      : 'Notunu yaz...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}