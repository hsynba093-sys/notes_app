import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/note.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final theme = Theme.of(context);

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
            onPressed: () =>
                app.setLanguage(app.language == 'ar' ? 'en' : 'ar'),
          ),
        ],
      ),
      body: app.notes.isEmpty
          ? Center(
              child: Text(
                app.t('no_notes'),
                style: TextStyle(color: theme.textTheme.bodySmall?.color),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: app.notes.length,
              itemBuilder: (context, i) {
                final n = app.notes[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      n.title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, app),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, AppProvider app) {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(app.t('add_note')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: app.t('title')),
            ),
            TextField(
              controller: contentCtrl,
              decoration: InputDecoration(labelText: app.t('content')),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(app.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isNotEmpty) {
                app.addNote(Note(
                  id: app.newId(),
                  title: titleCtrl.text.trim(),
                  content: contentCtrl.text.trim(),
                  date: app.getTodayDate(),
                ));
                Navigator.pop(context);
              }
            },
            child: Text(app.t('save')),
          ),
        ],
      ),
    );
  }
}
