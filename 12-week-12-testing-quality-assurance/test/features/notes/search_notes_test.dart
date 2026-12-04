import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/notes/domain/usecase/search_notes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_notes_repository.dart';

void main() {
  late FakeNotesRepository fakeRepository;
  late SearchNotesUseCase useCase;

  setUp(() {
    fakeRepository = FakeNotesRepository();
    useCase = SearchNotesUseCase(fakeRepository);
  });

  group('SearchNotesUseCase Unit Tests', () {
    test(
      'Kasus Normal: pencarian cocok tanpa memperhatikan huruf besar atau kecil',
      () async {
        // Arrange
        const query = 'tugas';

        // Act
        final (notes, failure) = await useCase(query);

        // Assert
        expect(failure, isNull);
        expect(notes, isNotNull);
        expect(notes!.length, equals(1));
        expect(notes.first.title, equals('Tugas Mobile Programming'));
      },
    );

    test(
      'Kasus Kosong: kata kunci yang tidak cocok mengembalikan daftar kosong',
      () async {
        // Arrange
        const query = 'topik tidak ada xyz';

        // Act
        final (notes, failure) = await useCase(query);

        // Assert
        expect(failure, isNull);
        expect(notes, isNotNull);
        expect(notes, isEmpty);
      },
    );

    test(
      'Kasus Tepi: teks kosong mengembalikan seluruh catatan',
      () async {
        // Arrange
        const query = '';

        // Act
        final (notes, failure) = await useCase(query);

        // Assert
        expect(failure, isNull);
        expect(notes, isNotNull);
        expect(notes!.length, equals(3));
        expect(fakeRepository.recordedQueries.last, equals(''));
      },
    );

    test(
      'Kasus Tepi: spasi berlebih dibersihkan sebelum memanggil repository',
      () async {
        // Arrange
        const query = '   riverpod   ';

        // Act
        final (notes, failure) = await useCase(query);

        // Assert
        expect(failure, isNull);
        expect(notes, isNotNull);
        expect(notes!.length, equals(1));
        expect(notes.first.title, contains('Riverpod'));
        expect(fakeRepository.recordedQueries.last, equals('riverpod'));
      },
    );

    test(
      'Kasus Tepi: input hanya spasi diperlakukan sebagai query kosong',
      () async {
        // Arrange
        const query = '     ';

        // Act
        final (notes, failure) = await useCase(query);

        // Assert
        expect(failure, isNull);
        expect(notes, isNotNull);
        expect(notes!.length, equals(3));
        expect(fakeRepository.recordedQueries.last, equals(''));
      },
    );

    test(
      'Kasus Gagal: error repository diteruskan sebagai Failure dan tidak menjadi daftar kosong',
      () async {
        // Arrange
        fakeRepository.failureToReturn =
            const CacheFailure('Gagal membaca basis data lokal');

        // Act
        final (notes, failure) = await useCase('flutter');

        // Assert
        expect(notes, isNull);
        expect(failure, isA<CacheFailure>());
        expect(failure!.message, equals('Gagal membaca basis data lokal'));
      },
    );
  });
}
