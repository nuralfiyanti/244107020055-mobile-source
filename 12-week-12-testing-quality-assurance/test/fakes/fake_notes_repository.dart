import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/notes/domain/entities/note.dart';
import 'package:campus_notify/features/notes/domain/repositories/notes_repository.dart';

/// Implementasi palsu [NotesRepository] untuk pengujian terkendali.
class FakeNotesRepository implements NotesRepository {
  FakeNotesRepository({
    List<Note>? initialNotes,
    this.failureToReturn,
  }) : notes = initialNotes ?? _defaultNotes();

  final List<Note> notes;
  Failure? failureToReturn;
  final List<String> recordedQueries = [];

  static List<Note> _defaultNotes() => [
        Note(
          id: '1',
          title: 'Tugas Mobile Programming',
          content: 'Mengerjakan Clean Architecture Week 9',
          updatedAt: DateTime(2026, 12, 1),
        ),
        Note(
          id: '2',
          title: 'Catatan Arsitektur Flutter',
          content: 'Feature first presentation domain data',
          updatedAt: DateTime(2026, 12, 2),
        ),
        Note(
          id: '3',
          title: 'Belajar Riverpod StateNotifier',
          content: 'Pahami autoDispose dan family provider',
          updatedAt: DateTime(2026, 12, 3),
        ),
      ];

  @override
  Future<(List<Note>?, Failure?)> searchNotesByTitle(String query) async {
    recordedQueries.add(query);

    if (failureToReturn != null) {
      return (null, failureToReturn);
    }

    if (query.isEmpty) {
      return (List<Note>.from(notes), null);
    }

    final normalized = query.toLowerCase();
    final matched = notes
        .where((note) => note.title.toLowerCase().contains(normalized))
        .toList();
    return (matched, null);
  }
}

