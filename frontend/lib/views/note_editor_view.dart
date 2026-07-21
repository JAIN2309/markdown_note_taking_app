import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../viewmodels/notes_viewmodel.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import '../services/export_helper.dart';

class NoteEditorView extends StatefulWidget {
  final String noteId;

  const NoteEditorView({super.key, required this.noteId});

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> with SingleTickerProviderStateMixin {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _tagController;
  late TabController _tabController;

  bool _isSplitMode = false;
  Note? _note;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
    _tagController = TextEditingController();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<NotesViewModel>();
      final notesList = viewModel.notes;
      _note = notesList.firstWhere((n) => n.id == widget.noteId);
      
      if (_note != null) {
        _titleController.text = _note!.title;
        _contentController.text = _note!.content;
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_note == null) return;

    final viewModel = context.read<NotesViewModel>();
    final updatedNote = _note!.copyWith(
      title: _titleController.text.trim().isEmpty ? "Untitled Note" : _titleController.text,
      content: _contentController.text,
      lastModified: DateTime.now(),
    );

    viewModel.updateNote(updatedNote);
  }

  void _insertMarkdown(String syntax, {int offsetOffset = 0}) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final start = selection.start;
    final end = selection.end;

    if (start >= 0) {
      final newText = text.replaceRange(start, end, syntax);
      _contentController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: start + syntax.length + offsetOffset,
        ),
      );
    } else {
      _contentController.text = text + syntax;
    }
    _saveChanges();
    setState(() {});
  }

  void _addTag(String tag) {
    if (tag.trim().isEmpty || _note == null) return;
    final formattedTag = tag.trim();
    if (!_note!.tags.contains(formattedTag)) {
      final newTags = List<String>.from(_note!.tags)..add(formattedTag);
      _note = _note!.copyWith(tags: newTags);
      _saveChanges();
      _tagController.clear();
      setState(() {});
    }
  }

  void _removeTag(String tag) {
    if (_note == null) return;
    final newTags = List<String>.from(_note!.tags)..remove(tag);
    _note = _note!.copyWith(tags: newTags);
    _saveChanges();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotesViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = viewModel.isDarkMode;

    if (_note == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    _isSplitMode = screenWidth > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Note'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            _saveChanges();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Export as Markdown (.md)',
            onPressed: () async {
              _saveChanges();
              final filename = "${_note!.title.replaceAll(RegExp(r'[\\/:*?"<>| ]'), '_')}.md";
              await ExportHelper.downloadFile(filename, _contentController.text);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Note exported successfully as $filename'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded),
            tooltip: 'Delete Note',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Note'),
                  content: const Text('Are you sure you want to delete this note permanently?'),
                  actions: [
                    TextButton(
                      child: const Text('Cancel'),
                      onPressed: () => Navigator.pop(context),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Delete'),
                      onPressed: () {
                        viewModel.deleteNote(_note!.id);
                        Navigator.pop(context); // close dialog
                        Navigator.pop(context); // close editor
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title text field
              TextField(
                controller: _titleController,
                onChanged: (_) => _saveChanges(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                decoration: const InputDecoration(
                  hintText: 'Enter title here...',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 8),

              // Tags manager row
              _buildTagsManager(context, colorScheme, isDark),
              const SizedBox(height: 12),

              // Formatter shortcuts bar
              _buildFormatShortcutsBar(colorScheme, isDark),
              const SizedBox(height: 12),

              // Mode Tabs for Mobile Layout
              if (!_isSplitMode) ...[
                TabBar(
                  controller: _tabController,
                  indicatorColor: colorScheme.primary,
                  labelColor: colorScheme.primary,
                  unselectedLabelColor: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                  tabs: const [
                    Tab(icon: Icon(Icons.edit_document), text: 'Edit'),
                    Tab(icon: Icon(Icons.menu_book_rounded), text: 'Preview'),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // Main workspace
              Expanded(
                child: _isSplitMode
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildEditorPane(isDark),
                          ),
                          const VerticalDivider(width: 24, thickness: 1),
                          Expanded(
                            child: _buildPreviewPane(colorScheme, isDark),
                          ),
                        ],
                      )
                    : TabBarView(
                        controller: _tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildEditorPane(isDark),
                          _buildPreviewPane(colorScheme, isDark),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagsManager(BuildContext context, ColorScheme colorScheme, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          // Tags listing
          ..._note!.tags.map((tag) {
            return Padding(
              padding: const EdgeInsets.only(right: 6.0),
              child: Chip(
                label: Text(tag),
                onDeleted: () => _removeTag(tag),
                deleteIconColor: colorScheme.primary,
                backgroundColor: colorScheme.primary.withOpacity(0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                side: BorderSide.none,
                labelStyle: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            );
          }),
          // Add tag button and input
          SizedBox(
            width: 140,
            child: TextField(
              controller: _tagController,
              onSubmitted: (val) => _addTag(val),
              decoration: InputDecoration(
                hintText: '+ Add tag...',
                hintStyle: TextStyle(fontSize: 12, color: colorScheme.primary),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                filled: true,
                fillColor: colorScheme.primary.withOpacity(0.04),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colorScheme.primary.withOpacity(0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colorScheme.primary.withOpacity(0.2)),
                ),
              ),
              style: const TextStyle(fontSize: 12),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFormatShortcutsBar(ColorScheme colorScheme, bool isDark) {
    final list = [
      {'icon': Icons.format_bold_rounded, 'syntax': '****', 'offset': -2, 'tooltip': 'Bold'},
      {'icon': Icons.format_italic_rounded, 'syntax': '**', 'offset': -1, 'tooltip': 'Italic'},
      {'icon': Icons.title_rounded, 'syntax': '# ', 'offset': 0, 'tooltip': 'Header 1'},
      {'icon': Icons.format_list_bulleted_rounded, 'syntax': '- ', 'offset': 0, 'tooltip': 'List'},
      {'icon': Icons.code_rounded, 'syntax': '``', 'offset': -1, 'tooltip': 'Code'},
      {'icon': Icons.link_rounded, 'syntax': '[]()', 'offset': -3, 'tooltip': 'Link'},
      {'icon': Icons.check_box_outlined, 'syntax': '- [ ] ', 'offset': 0, 'tooltip': 'Todo list'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];
          return Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: InkWell(
              onTap: () {
                _insertMarkdown(
                  item['syntax'] as String,
                  offsetOffset: item['offset'] as int,
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurf : AppTheme.lightSurf,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? AppTheme.darkSurfBorder : AppTheme.lightSurfBorder,
                  ),
                ),
                child: Center(
                  child: Icon(
                    item['icon'] as IconData,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditorPane(bool isDark) {
    return TextField(
      controller: _contentController,
      onChanged: (_) => _saveChanges(),
      maxLines: null,
      keyboardType: TextInputType.multiline,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 14,
        height: 1.5,
      ),
      decoration: InputDecoration(
        hintText: 'Start writing your Markdown notes here...',
        hintStyle: TextStyle(
          color: isDark ? AppTheme.darkTextSecondary.withOpacity(0.5) : AppTheme.lightTextSecondary.withOpacity(0.5),
        ),
        filled: true,
        fillColor: isDark ? AppTheme.darkSurf.withOpacity(0.2) : AppTheme.lightBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: isDark ? const BorderSide(color: AppTheme.darkSurfBorder) : const BorderSide(color: AppTheme.lightSurfBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: isDark ? const BorderSide(color: AppTheme.darkSurfBorder) : const BorderSide(color: AppTheme.lightSurfBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: isDark ? const BorderSide(color: AppTheme.darkSurfBorder) : const BorderSide(color: AppTheme.lightSurfBorder),
        ),
      ),
    );
  }

  Widget _buildPreviewPane(ColorScheme colorScheme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurf.withOpacity(0.4) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.darkSurfBorder : AppTheme.lightSurfBorder,
        ),
      ),
      child: Markdown(
        data: _contentController.text.isEmpty
            ? "*Nothing to preview yet. Start typing!*"
            : _contentController.text,
        physics: const BouncingScrollPhysics(),
        selectable: true,
        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
          p: TextStyle(
            fontSize: 15,
            height: 1.6,
            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
          h1: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
          h2: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.secondary,
          ),
          code: TextStyle(
            fontFamily: 'monospace',
            backgroundColor: isDark ? Colors.black12 : Colors.grey.withOpacity(0.1),
            color: isDark ? AppTheme.darkAccentPrimary : AppTheme.lightAccentPrimary,
          ),
          codeblockDecoration: BoxDecoration(
            color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppTheme.darkSurfBorder : AppTheme.lightSurfBorder,
            ),
          ),
        ),
      ),
    );
  }
}
