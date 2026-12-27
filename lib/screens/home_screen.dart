import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/note.dart';
import 'trash_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final list = app.filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: Text(app.t('app_title')),
        actions: [
          IconButton(
            icon: Icon(app.darkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => app.setDarkMode(!app.darkMode),
          ),
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () => app.setLanguage(app.language == 'ar' ? 'en' : 'ar'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TrashScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => app.setSearch(v),
              decoration: InputDecoration(
                hintText: app.t('search'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(child: Text(app.t('no_notes')))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final n = list[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onLongPress: () => _showAddDialog(context, app, note: n),
                          title: Text(n.title,
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(
                            n.content.isEmpty ? app.t('no_content') : n.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  n.saved ? Icons.bookmark : Icons.bookmark_border,
                                  color: Colors.blue,
                                ),
                                onPressed: () => app.toggleSaved(n.id),
                              ),
                              IconButton(
                                icon: Icon(
                                  n.loved ? Icons.favorite : Icons.favorite_border,
                                  color: Colors.pink,
                                ),
                                onPressed: () => app.toggleLoved(n.id),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => app.moveToTrash(n.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, app),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, AppProvider app, {Note? note}) {
    final titleCtrl = TextEditingController(text: note?.title ?? '');
    final contentCtrl = TextEditingController(text: note?.content ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16, right: 16, top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(note == null ? app.t('add_note') : app.t('edit_note'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: app.t('title')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: contentCtrl,
                decoration: InputDecoration(labelText: app.t('content')),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(app.t('cancel')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;
                        if (note == null) {
                          app.addNote(Note(
                            id: app.newId(),
                            title: title,
                            content: contentCtrl.text.trim(),
                            date: app.getTodayDate(),
                          ));
                        } else {
                          note.title = title;
                          note.content = contentCtrl.text.trim();
                          app.updateNote(note);
                        }
                        Navigator.pop(ctx);
                      },
                      child: Text(app.t('save')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
