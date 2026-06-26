import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';
import 'add_note_screen.dart';
import 'note_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Note> _filterNotes(List<Note> notes, NoteCategory? category) {
    return notes.where((note) {
      final matchesCategory = category == null || note.category == category;
      final matchesSearch = _searchQuery.isEmpty ||
          note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StackNote', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: '🗂 Tümü'),
            Tab(text: '💡 Fikir'),
            Tab(text: '💻 Kod'),
            Tab(text: '📝 Not'),
            Tab(text: '🔗 Link'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SearchBar(
              hintText: 'Ara...',
              leading: const Icon(Icons.search),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<Note>('notes').listenable(),
              builder: (context, Box<Note> box, _) {
                final allNotes = box.values.toList().cast<Note>();
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildNoteGrid(context, _filterNotes(allNotes, null)),
                    _buildNoteGrid(context, _filterNotes(allNotes, NoteCategory.idea)),
                    _buildNoteGrid(context, _filterNotes(allNotes, NoteCategory.code)),
                    _buildNoteGrid(context, _filterNotes(allNotes, NoteCategory.note)),
                    _buildNoteGrid(context, _filterNotes(allNotes, NoteCategory.link)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddNoteScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Not'),
      ),
    );
  }

  Widget _buildNoteGrid(BuildContext context, List<Note> notes) {
    if (notes.isEmpty) {
      return const Center(
        child: Text('Henüz not yok 📭', style: TextStyle(fontSize: 16)),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: notes.length,
      itemBuilder: (context, index) => _NoteCard(note: notes[index]),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: note.categoryColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: note.categoryColor.withValues(alpha: 0.4)),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(note.categoryEmoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(note.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Expanded(
              child: Text(note.content,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    fontFamily: note.category == NoteCategory.code ? 'monospace' : null,
                  ),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: note.categoryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(note.categoryName,
                  style: const TextStyle(color: Colors.white, fontSize: 10)),
            ),
          ],
        ),
      ),
    );
  }
}