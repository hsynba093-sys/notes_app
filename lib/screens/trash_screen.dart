import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(app.t('trash')),
        actions: [
          if (app.trash.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              onPressed: () => app.emptyTrash(),
            ),
        ],
      ),
      body: app.trash.isEmpty
          ? Center(child: Text(app.t('empty_trash')))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: app.trash.length,
              itemBuilder: (context, i) {
                final n = app.trash[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(n.title),
                    subtitle: Text(
                      n.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.restore, color: Colors.green),
                          onPressed: () => app.restoreFromTrash(n.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_forever, color: Colors.red),
                          onPressed: () => app.deletePermanently(n.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
