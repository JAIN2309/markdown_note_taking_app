import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_note_taking_app/models/note.dart';

void main() {
  group('Note Model CRUD tests', () {
    test('JSON serialization parsing works', () {
      final jsonMap = {
        'id': 'abc-123',
        'title': 'Test Title',
        'content': 'Test Content',
        'tags': ['Work', 'Important'],
        'lastModified': '2026-07-21T12:00:00.000',
      };

      final note = Note.fromJson(jsonMap);

      expect(note.id, 'abc-123');
      expect(note.title, 'Test Title');
      expect(note.content, 'Test Content');
      expect(note.tags, containsAll(['Work', 'Important']));
      expect(note.lastModified, DateTime.parse('2026-07-21T12:00:00.000'));
    });

    test('toJson serialization works', () {
      final note = Note(
        id: '999',
        title: 'New note',
        content: 'Markdown content',
        tags: ['Guides'],
        lastModified: DateTime.parse('2026-07-21T15:00:00.000'),
      );

      final jsonMap = note.toJson();

      expect(jsonMap['id'], '999');
      expect(jsonMap['title'], 'New note');
      expect(jsonMap['content'], 'Markdown content');
      expect(jsonMap['tags'], contains('Guides'));
      expect(jsonMap['lastModified'], '2026-07-21T15:00:00.000');
    });
  });
}
