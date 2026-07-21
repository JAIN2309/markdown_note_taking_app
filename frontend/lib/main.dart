import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'viewmodels/notes_viewmodel.dart';
import 'views/note_list_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => NotesViewModel(),
      child: const MarkdownNotesApp(),
    ),
  );
}

class MarkdownNotesApp extends StatelessWidget {
  const MarkdownNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotesViewModel>();

    return MaterialApp(
      title: 'Markdown Notes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: viewModel.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const NoteListView(),
    );
  }
}
