import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/notes/presentation/pages/notes_page.dart';
import 'package:campus_notify/features/notes/presentation/providers/notes_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_notes_repository.dart';

void main() {
  late FakeNotesRepository fakeRepository;

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        notesRepositoryProvider.overrideWithValue(fakeRepository),
      ],
      child: const MaterialApp(
        home: NotesPage(),
      ),
    );
  }

  setUp(() {
    fakeRepository = FakeNotesRepository();
  });

  group('NotesPage Widget Tests', () {
    testWidgets(
      'Tampilan Awal: menampilkan daftar catatan tanpa tombol hapus dan tanpa status kosong',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(createWidgetUnderTest());

        // Act
        await tester.pumpAndSettle();

        // Assert
        expect(find.byKey(const Key('notes_search_field')), findsOneWidget);
        expect(find.byKey(const Key('notes_list_view')), findsOneWidget);
        expect(find.text('Tugas Mobile Programming'), findsOneWidget);
        expect(find.text('Catatan Arsitektur Flutter'), findsOneWidget);
        expect(find.text('Belajar Riverpod StateNotifier'), findsOneWidget);
        expect(find.byIcon(Icons.clear), findsNothing);
        expect(find.byKey(const Key('notes_empty_state')), findsNothing);
      },
    );

    testWidgets(
      'Pencarian & Tombol Hapus: menyaring daftar lalu memulihkan semua catatan saat clear ditekan',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // Act: ketik kata kunci pencarian
        await tester.enterText(
          find.byKey(const Key('notes_search_field')),
          '   flutter   ',
        );
        await tester.pumpAndSettle();

        // Assert: hanya catatan yang cocok dan tombol clear tampil
        expect(find.text('Catatan Arsitektur Flutter'), findsOneWidget);
        expect(find.text('Tugas Mobile Programming'), findsNothing);
        expect(find.byIcon(Icons.clear), findsOneWidget);

        // Act: tekan tombol hapus pencarian
        await tester.tap(find.byIcon(Icons.clear));
        await tester.pumpAndSettle();

        // Assert: seluruh daftar catatan kembali tampil
        expect(find.byIcon(Icons.clear), findsNothing);
        expect(find.text('Tugas Mobile Programming'), findsOneWidget);
        expect(find.text('Catatan Arsitektur Flutter'), findsOneWidget);
        expect(find.text('Belajar Riverpod StateNotifier'), findsOneWidget);
      },
    );

    testWidgets(
      'Status Kosong: menampilkan pesan kosong saat query tidak cocok',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // Act
        await tester.enterText(
          find.byKey(const Key('notes_search_field')),
          'kata tidak ditemukan 123',
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.byKey(const Key('notes_empty_state')), findsOneWidget);
        expect(find.text('Catatan tidak ditemukan'), findsOneWidget);
        expect(find.byKey(const Key('notes_list_view')), findsNothing);
      },
    );

    testWidgets(
      'Status Error: menampilkan pesan kesalahan saat repository gagal',
      (WidgetTester tester) async {
        // Arrange
        fakeRepository.failureToReturn =
            const CacheFailure('Penyimpanan lokal bermasalah');

        // Act
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        // Assert: error tampil jelas dan tidak berubah menjadi status kosong
        expect(
          find.textContaining('Terjadi kesalahan:'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Penyimpanan lokal bermasalah'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('notes_empty_state')), findsNothing);
        expect(find.byKey(const Key('notes_list_view')), findsNothing);
      },
    );
  });
}
