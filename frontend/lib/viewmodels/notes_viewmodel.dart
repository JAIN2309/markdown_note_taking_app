import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class NotesViewModel extends ChangeNotifier {
  List<Note> _notes = [];
  List<Note> get notes => _notes;

  List<Note> _filteredNotes = [];
  List<Note> get filteredNotes => _filteredNotes;

  Note? _activeNote;
  Note? get activeNote => _activeNote;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String _searchQuery = "";
  String get searchQuery => _searchQuery;

  String _selectedTag = "All";
  String get selectedTag => _selectedTag;

  List<String> _allTags = ["All"];
  List<String> get allTags => _allTags;

  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;

  NotesViewModel() {
    _init();
  }

  Future<void> _init() async {
    await _loadSettings();
    await _loadNotesFromStorage();
  }

  // Load preferences from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool('isDarkMode') ?? true;
      notifyListeners();
    } catch (e) {
      debugPrint("Failed to load settings: $e");
    }
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
  }

  // Load notes database
  Future<void> _loadNotesFromStorage() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final notesString = prefs.getString('notes_db');
      
      if (notesString != null) {
        final List<dynamic> jsonList = json.decode(notesString);
        _notes = jsonList.map((item) => Note.fromJson(item)).toList();
        
        // Sort notes by last modified date (descending)
        _notes.sort((a, b) => b.lastModified.compareTo(a.lastModified));
      } else {
        // Populate with starter notes if empty
        _notes = _getStarterNotes();
        await _saveNotesToStorage();
      }
      
      _updateTags();
      _applyFilters();
      
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      debugPrint("Failed to load notes: $e");
    }
    notifyListeners();
  }

  // Save notes database
  Future<void> _saveNotesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = _notes.map((n) => n.toJson()).toList();
      await prefs.setString('notes_db', json.encode(notesJson));
    } catch (e) {
      debugPrint("Failed to save notes: $e");
    }
  }

  void _updateTags() {
    final tagsSet = <String>{};
    for (var note in _notes) {
      tagsSet.addAll(note.tags);
    }
    _allTags = ["All", ...tagsSet.toList()..sort()];
  }

  void _applyFilters() {
    _filteredNotes = _notes.where((note) {
      final matchesSearch = note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesTag = _selectedTag == "All" || note.tags.contains(_selectedTag);
      
      return matchesSearch && matchesTag;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setSelectedTag(String tag) {
    _selectedTag = tag;
    _applyFilters();
    notifyListeners();
  }

  // Active note coordinator
  void setActiveNote(Note? note) {
    _activeNote = note;
    notifyListeners();
  }

  // CRUD Operations
  Future<Note> createNewNote() async {
    final newNote = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: "Untitled Note",
      content: "",
      tags: ["Personal"],
      lastModified: DateTime.now(),
    );
    
    _notes.insert(0, newNote);
    _activeNote = newNote;
    
    _updateTags();
    _applyFilters();
    await _saveNotesToStorage();
    notifyListeners();
    
    return newNote;
  }

  Future<void> updateNote(Note updatedNote) async {
    final index = _notes.indexWhere((n) => n.id == updatedNote.id);
    if (index != -1) {
      // Set modification timestamp
      final noteToSave = updatedNote.copyWith(lastModified: DateTime.now());
      _notes[index] = noteToSave;
      
      // Move to top of list since it is most recently modified
      _notes.removeAt(index);
      _notes.insert(0, noteToSave);
      
      _activeNote = noteToSave;
      _updateTags();
      _applyFilters();
      await _saveNotesToStorage();
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    if (_activeNote?.id == id) {
      _activeNote = null;
    }
    
    _updateTags();
    _applyFilters();
    await _saveNotesToStorage();
    notifyListeners();
  }

  // Starter notes template
  List<Note> _getStarterNotes() {
    return [
      Note(
        id: "1",
        title: "Welcome to Markdown Notes 🚀",
        content: """# Welcome to Markdown Notes!

This is an offline, distraction-free markdown note-taking workspace.

## Features:
1. **Live Preview Rendering:** On large displays, view edits side-by-side. On mobile, toggle screens easily.
2. **Offline Mode:** All notes are saved to local device browser storage.
3. **Tags Organizer:** Organize and filter notes with category tags.
4. **Search System:** Search notes instantly.

## Markdown Cheat Sheet:
* Use standard headers like `# Heading 1` or `## Heading 2`.
* Format text in **bold** or *italics*.
* Create bullet lists:
  * Item A
  * Item B
* Write inline code `var note = new Note();` or block codes:
```dart
void main() {
  print("Hello Notes!");
}
```

Enjoy writing!""",
        tags: ["Guide", "Personal"],
        lastModified: DateTime.now(),
      ),
      Note(
        id: "2",
        title: "Coding Todo List 💻",
        content: """# Coding Todo List

- [x] Complete Random Dev Quote CLI
- [x] Set up local database triggers
- [ ] Build Markdown Note-Taking app
- [ ] Push changes to GitHub Pages
- [ ] Sync links into central index portfolio""",
        tags: ["Work", "Todo"],
        lastModified: DateTime.now().subtract(const Duration(hours: 1)),
      )
    ];
  }
}
