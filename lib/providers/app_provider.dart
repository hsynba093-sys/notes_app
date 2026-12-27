import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';
import '../services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  static const _key = 'notes_app_data';
  final _uuid = const Uuid();

  List<Note> notes = [];
  List<Note> trash = [];
  bool darkMode = false;
  String language = 'ar';
  String searchTerm = '';

  List<Note> get filteredNotes {
    if (searchTerm.trim().isEmpty) return notes;
    final term = searchTerm.toLowerCase();
    return notes
        .where((n) =>
            n.title.toLowerCase().contains(term) ||
            n.content.toLowerCase().contains(term))
        .toList();
  }

  String t(String key) {
    final ar = {
      'app_title': 'ملاحظاتي',
      'add_note': 'ملاحظة جديدة',
      'edit_note': 'تعديل ملاحظة',
      'title': 'العنوان',
      'content': 'المحتوى',
      'cancel': 'إلغاء',
      'save': 'حفظ',
      'no_notes': 'لا توجد ملاحظات',
      'no_content': 'بدون محتوى',
      'trash': 'سلة المحذوفات',
      'empty_trash': 'السلة فارغة',
      'restore': 'استعادة',
      'delete_forever': 'حذف نهائي',
      'empty_all': 'تفريغ السلة',
      'search': 'ابحث...',
      'notify': 'تذكير',
      'notify_none': 'بدون تذكير',
      'notify_set': 'وقت التذكير',
      'pick_time': 'اختر وقت التذكير',
    };
    final en = {
      'app_title': 'My Notes',
      'add_note': 'New Note',
      'edit_note': 'Edit Note',
      'title': 'Title',
      'content': 'Content',
      'cancel': 'Cancel',
      'save': 'Save',
      'no_notes': 'No notes',
      'no_content': 'No content',
      'trash': 'Trash',
      'empty_trash': 'Trash is empty',
      'restore': 'Restore',
      'delete_forever': 'Delete',
      'empty_all': 'Empty Trash',
      'search': 'Search...',
      'notify': 'Remind',
      'notify_none': 'No reminder',
      'notify_set': 'Reminder time',
      'pick_time': 'Pick reminder time',
    };
    return (language == 'ar' ? ar[key] : en[key]) ?? key;
  }

  Future<void> init() async {
    await loadData();
    notifyListeners();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      _addSample();
      return;
    }
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      notes = (data['notes'] as List?)?.map((e) => Note.fromJson(e)).toList() ?? [];
      trash = (data['trash'] as List?)?.map((e) => Note.fromJson(e)).toList() ?? [];
      darkMode = data['darkMode'] ?? false;
      language = data['language'] ?? 'ar';
    } catch (_) {
      _addSample();
    }
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'notes': notes.map((e) => e.toJson()).toList(),
        'trash': trash.map((e) => e.toJson()).toList(),
        'darkMode': darkMode,
        'language': language,
      }),
    );
  }

  void _addSample() {
    final today = DateTime.now().toIso8601String().split('T')[0];
    notes = [
      Note(
        id: _uuid.v4(),
        title: 'مرحباً بك',
        content: 'هذا تطبيق الملاحظات البسيط. أضف ملاحظتك الأولى!',
        date: today,
      ),
      Note(
        id: _uuid.v4(),
        title: 'ملاحظة ثانية',
        content: 'يمكنك تعديل أو حذف الملاحظات.',
        date: today,
      ),
    ];
    saveData();
  }

  Future<void> addNote(Note n) async {
    notes.add(n);
    await _scheduleIfNeeded(n);
    await saveData();
    notifyListeners();
  }

  Future<void> updateNote(Note n) async {
    final i = notes.indexWhere((e) => e.id == n.id);
    if (i != -1) {
      notes[i] = n;
      await _scheduleIfNeeded(n);
      await saveData();
      notifyListeners();
    }
  }

  Future<void> _scheduleIfNeeded(Note n) async {
    if (n.notifyAt != null && n.notifyAt!.isNotEmpty) {
      final dt = DateTime.tryParse(n.notifyAt!);
      if (dt != null && dt.isAfter(DateTime.now())) {
        await NotificationService.schedule(
          id: n.id.hashCode,
          title: n.title,
          body: n.content.isEmpty ? 'تذكير بملاحظة' : n.content,
          when: dt,
        );
        return;
      }
    }
    await NotificationService.cancel(n.id.hashCode);
  }

  Future<void> moveToTrash(String id) async {
    final i = notes.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final n = notes.removeAt(i);
    n.deletedDate = DateTime.now().toString();
    trash.add(n);
    await NotificationService.cancel(n.id.hashCode);
    await saveData();
    notifyListeners();
  }

  Future<void> restoreFromTrash(String id) async {
    final i = trash.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final n = trash.removeAt(i);
    n.deletedDate = null;
    notes.add(n);
    await saveData();
    notifyListeners();
  }

  Future<void> deletePermanently(String id) async {
    trash.removeWhere((e) => e.id == id);
    await NotificationService.cancel(id.hashCode);
    await saveData();
    notifyListeners();
  }

  Future<void> emptyTrash() async {
    for (final n in trash) {
      await NotificationService.cancel(n.id.hashCode);
    }
    trash.clear();
    await saveData();
    notifyListeners();
  }

  Future<void> toggleSaved(String id) async {
    final n = notes.firstWhere((e) => e.id == id);
    n.saved = !n.saved;
    await saveData();
    notifyListeners();
  }

  Future<void> toggleLoved(String id) async {
    final n = notes.firstWhere((e) => e.id == id);
    n.loved = !n.loved;
    await saveData();
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    darkMode = v;
    await saveData();
    notifyListeners();
  }

  Future<void> setLanguage(String l) async {
    language = l;
    await saveData();
    notifyListeners();
  }

  void setSearch(String s) {
    searchTerm = s;
    notifyListeners();
  }

  String getTodayDate() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  String newId() => _uuid.v4();
}
