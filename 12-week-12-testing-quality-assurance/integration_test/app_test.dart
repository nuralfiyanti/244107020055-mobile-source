import 'package:campus_notify/features/notes/presentation/pages/notes_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Alur utama fitur catatan: tampil, cari, hapus, dan kosong',
      (WidgetTester tester) async {
    // Arrange
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: NotesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Assert kondisi awal daftar catatan tampil
    expect(find.byKey(const Key('notes_list_view')), findsOneWidget);
    expect(find.text('Tugas Mobile Programming'), findsOneWidget);
    expect(find.text('Catatan Arsitektur Flutter'), findsOneWidget);
    expect(find.text('Belajar Riverpod StateNotifier'), findsOneWidget);

    // Act: cari catatan berdasarkan judul
    final searchField = find.byKey(const Key('notes_search_field'));
    await tester.enterText(searchField, 'Riverpod');
    await tester.pumpAndSettle();

    // Assert hasil pencarian
    expect(find.text('Belajar Riverpod StateNotifier'), findsOneWidget);
    expect(find.text('Tugas Mobile Programming'), findsNothing);

    // Act: tekan tombol hapus pencarian
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();

    // Assert seluruh catatan tampil kembali
    expect(find.text('Tugas Mobile Programming'), findsOneWidget);
    expect(find.text('Catatan Arsitektur Flutter'), findsOneWidget);

    // Act: masukkan kata kunci yang tidak ada
    await tester.enterText(searchField, 'catatan tidak tersedia');
    await tester.pumpAndSettle();

    // Assert status kosong tampil
    expect(find.byKey(const Key('notes_empty_state')), findsOneWidget);
    expect(find.text('Catatan tidak ditemukan'), findsOneWidget);
  });
}

