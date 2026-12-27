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
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TrashScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => app.setSearch(v),
              textDirection: app.language == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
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
                          title: Text(
                            n.title,
                            textDirection: app.language == 'ar'
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            n.content.isEmpty ? app.t('no_content') : n.content,
                            textDirection: app.language == 'ar'
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (n.notifyAt != null)
                                const Icon(Icons.notifications_active,
                                    size: 16, color: Colors.orange),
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
    DateTime? notifyAt =
        note?.notifyAt != null ? DateTime.tryParse(note!.notifyAt!) : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> pickTime() async {
              final now = DateTime.now();
              final date = await showDatePicker(
                context: ctx,
                initialDate: notifyAt ?? now,
                firstDate: now,
                lastDate: now.add(const Duration(days: 365)),
              );
              if (date == null) return;
              if (!ctx.mounted) return;
              final time = await showTimePicker(
                context: ctx,
                initialTime: TimeOfDay.fromDateTime(notifyAt ?? now),
              );
              if (time == null) return;
              setSheetState(() {
                notifyAt =
                    DateTime(date.year, date.month, date.day, time.hour, time.minute);
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    note == null ? app.t('add_note') : app.t('edit_note'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    textDirection: app.language == 'ar'
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    decoration: InputDecoration(labelText: app.t('title')),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: contentCtrl,
                    textDirection: app.language == 'ar'
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    decoration: InputDecoration(labelText: app.t('content')),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: pickTime,
                          icon: const Icon(Icons.notifications),
                          label: Text(
                            notifyAt == null
                                ? app.t('notify_none')
                                : '${notifyAt!.year}/${notifyAt!.month}/${notifyAt!.day} ${notifyAt!.hour.toString().padLeft(2, '0')}:${notifyAt!.minute.toString().padLeft(2, '0')}',
                          ),
                        ),
                      ),
                      if (notifyAt != null)
                        IconButton(
                          icon: const Icon(Icons.clear, color: Colors.red),
                          onPressed: () => setSheetState(() => notifyAt = null),
                        ),
                    ],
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
                          onPressed: () async {
                            final title = titleCtrl.text.trim();
                            if (title.isEmpty) return;
                            final notifyStr = notifyAt?.toIso8601String();
                            if (note == null) {
                              await app.addNote(Note(
                                id: app.newId(),
                                title: title,
                                content: contentCtrl.text.trim(),
                                date: app.getTodayDate(),
                                notifyAt: notifyStr,
                              ));
                            } else {
                              note.title = title;
                              note.content = contentCtrl.text.trim();
                              note.notifyAt = notifyStr;
                              await app.updateNote(note);
                            }
                            if (ctx.mounted) Navigator.pop(ctx); // ✅ بعد الحفظ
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
      },
    );
  }
}
