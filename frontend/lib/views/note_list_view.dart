import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/notes_viewmodel.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import 'note_editor_view.dart';

class NoteListView extends StatelessWidget {
  const NoteListView({super.key});

  String _getFormattedDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return "Just now";
    } else if (difference.inHours < 1) {
      return "${difference.inMinutes}m ago";
    } else if (difference.inDays < 1) {
      return "${difference.inHours}h ago";
    } else {
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotesViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = viewModel.isDarkMode;

    if (viewModel.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_note_rounded, color: colorScheme.primary, size: 28),
            const SizedBox(width: 10),
            Text(
              'Markdown Notes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => viewModel.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search input
              TextField(
                onChanged: (val) => viewModel.setSearchQuery(val),
                decoration: InputDecoration(
                  hintText: 'Search notes or tags...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: isDark ? AppTheme.darkSurf : AppTheme.lightSurf,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark ? AppTheme.darkSurfBorder : AppTheme.lightSurfBorder,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark ? AppTheme.darkSurfBorder : AppTheme.lightSurfBorder,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Tags choice chips
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: viewModel.allTags.length,
                  itemBuilder: (context, index) {
                    final tag = viewModel.allTags[index];
                    final isSelected = viewModel.selectedTag == tag;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(tag),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            viewModel.setSelectedTag(tag);
                          }
                        },
                        selectedColor: colorScheme.primary,
                        backgroundColor: isDark ? AppTheme.darkSurf : AppTheme.lightSurf,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : isDark
                                  ? AppTheme.darkTextSecondary
                                  : AppTheme.lightTextSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.transparent
                              : isDark
                                  ? AppTheme.darkSurfBorder
                                  : AppTheme.lightSurfBorder,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Notes List Grid
              Expanded(
                child: viewModel.filteredNotes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.note_alt_outlined,
                              size: 64,
                              color: colorScheme.primary.withOpacity(0.3),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No notes found',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 1,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: MediaQuery.of(context).size.width > 800 ? 1.5 : 2.5,
                        ),
                        itemCount: viewModel.filteredNotes.length,
                        itemBuilder: (context, index) {
                          final note = viewModel.filteredNotes[index];
                          return _buildNoteCard(context, viewModel, note);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final newNote = await viewModel.createNewNote();
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NoteEditorView(noteId: newNote.id),
              ),
            );
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Note'),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context, NotesViewModel viewModel, Note note) {
    final isDark = viewModel.isDarkMode;
    final colorScheme = Theme.of(context).colorScheme;

    // Truncate preview text
    String previewText = note.content.replaceAll(RegExp(r'[#*`\-_[\]()]'), '').trim();
    if (previewText.length > 90) {
      previewText = "${previewText.substring(0, 90)}...";
    }
    if (previewText.isEmpty) {
      previewText = "Empty note content";
    }

    return Card(
      child: InkWell(
        onTap: () {
          viewModel.setActiveNote(note);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteEditorView(noteId: note.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Text(
                    _getFormattedDate(note.lastModified),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  previewText,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Tags Row
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: note.tags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 10,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
