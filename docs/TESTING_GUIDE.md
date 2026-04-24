# Flutter Testing Guide — Tanda Tangan Digital Flutter

Panduan komprehensif untuk testing strategies, patterns, dan best practices
pada project TTDigital, dengan fokus pada domain logic testing, Cubit
state testing, widget testing, dan canvas/export testing.

**Last Updated**: March 29, 2026

## Overview

Testing strategy mengikuti prinsip **F.I.R.S.T** (Fast, Independent,
Repeatable, Self-Validating, Timely) dan mencakup coverage di semua layer:

- **Unit Testing**: Domain value objects, business rules, use cases
- **Cubit Testing**: State transitions, emission sequences
- **Widget Testing**: UI rendering, user interaction, responsive layout
- **Integration Testing**: Complete user flows (save pipeline, permission flow)

## General Testing Principles

### Core Rules

- Test Use Cases dan Entities secara **terisolasi** (in-memory, tanpa device)
- Domain tests **tidak boleh** import Flutter atau platform plugin
- Cubit tests menggunakan `bloc_test` dengan `blocTest<>()` pattern
- Widget tests menggunakan `flutter_test` dan `WidgetTester`
- Mock external dependencies via `mocktail`
- Infrastructure adapter tests boleh menggunakan mock platform channels

### Test Structure

```text
test/
├── src/
│   ├── app/
│   │   ├── theme/                    # Theme token tests
│   │   └── responsive/               # Breakpoint & layout token tests
│   ├── features/
│   │   ├── signature_workspace/
│   │   │   ├── domain/               # FileName, Stroke, business rules
│   │   │   ├── application/          # SaveSignatureUseCase
│   │   │   ├── presentation/
│   │   │   │   ├── cubit/            # WorkspaceCubit tests
│   │   │   │   └── widgets/          # Canvas widget, action row tests
│   │   │   └── infrastructure/       # MediaStorage adapter tests
│   │   ├── splash/presentation/
│   │   ├── main_menu/presentation/
│   │   ├── help/presentation/
│   │   └── about/presentation/
│   └── core/                         # Result type, utility tests
└── widget_test.dart
```

## Domain Layer Testing

### Value Object Tests

```dart
group('FileName', () {
  test('should trim whitespace when created', () {
    final name = FileName('  my signature  ');
    expect(name.value, equals('my signature'));
  });

  test('should replace forbidden characters with underscore', () {
    final name = FileName('my/file:name');
    expect(name.value, equals('my_file_name'));
  });

  test('should fail when empty after sanitization', () {
    expect(
      () => FileName('///'),
      throwsA(isA<EmptyFileNameException>()),
    );
  });
});
```

### Business Rule Tests

```dart
group('CollisionResolver', () {
  test('should append timestamp suffix on collision', () {
    final resolver = CollisionResolver(
      timeProvider: FakeTimeProvider(DateTime(2026, 3, 29, 14, 30, 0)),
    );
    final resolved = resolver.resolve('signature', exists: true);
    expect(resolved, equals('signature_20260329_143000'));
  });

  test('should return original name when no collision', () {
    final resolver = CollisionResolver(
      timeProvider: FakeTimeProvider(DateTime.now()),
    );
    final resolved = resolver.resolve('signature', exists: false);
    expect(resolved, equals('signature'));
  });
});
```

## Application Layer Testing

### Use Case Tests

```dart
group('SaveSignatureUseCase', () {
  late SaveSignatureUseCase useCase;
  late MockMediaStorageGateway mockStorage;
  late MockPermissionGateway mockPermission;
  late MockImageExporter mockExporter;

  setUp(() {
    mockStorage = MockMediaStorageGateway();
    mockPermission = MockPermissionGateway();
    mockExporter = MockImageExporter();
    useCase = SaveSignatureUseCase(
      storage: mockStorage,
      permission: mockPermission,
      exporter: mockExporter,
    );
  });

  test('should return failure when canvas is empty', () async {
    final request = SaveSignatureRequest(
      strokes: [],
      fileName: 'test',
      format: ExportFormat.jpg,
    );
    final result = await useCase.execute(request);
    expect(result.isFailure, isTrue);
    expect(result.failureReason, SaveFailureReason.emptyCanvas);
  });

  test('should request permission before saving', () async {
    when(() => mockPermission.requestIfNeeded())
        .thenAnswer((_) async => true);
    when(() => mockExporter.export(any(), any()))
        .thenAnswer((_) async => Uint8List(100));
    when(() => mockStorage.save(any(), any(), any()))
        .thenAnswer((_) async => '/path/to/file.jpg');

    final request = SaveSignatureRequest(
      strokes: [fakeStroke],
      fileName: 'test',
      format: ExportFormat.jpg,
    );
    await useCase.execute(request);

    verify(() => mockPermission.requestIfNeeded()).called(1);
  });
});
```

## Cubit Testing

### WorkspaceCubit Tests

```dart
import 'package:bloc_test/bloc_test.dart';

group('WorkspaceCubit', () {
  late WorkspaceCubit cubit;
  late MockSaveSignatureUseCase mockSaveUseCase;

  setUp(() {
    mockSaveUseCase = MockSaveSignatureUseCase();
    cubit = WorkspaceCubit(saveUseCase: mockSaveUseCase);
  });

  tearDown(() => cubit.close());

  blocTest<WorkspaceCubit, WorkspaceState>(
    'should start with empty state',
    build: () => cubit,
    verify: (cubit) {
      expect(cubit.state.isEmpty, isTrue);
      expect(cubit.state.strokes, isEmpty);
    },
  );

  blocTest<WorkspaceCubit, WorkspaceState>(
    'should emit dirty state when stroke added',
    build: () => cubit,
    act: (cubit) => cubit.addStroke(fakeStroke),
    expect: () => [
      isA<WorkspaceState>()
          .having((s) => s.isDirty, 'isDirty', isTrue)
          .having((s) => s.strokes.length, 'strokes', 1),
    ],
  );

  blocTest<WorkspaceCubit, WorkspaceState>(
    'should emit empty state when canvas cleared',
    build: () => cubit,
    seed: () => WorkspaceState(strokes: [fakeStroke]),
    act: (cubit) => cubit.clearCanvas(),
    expect: () => [
      isA<WorkspaceState>()
          .having((s) => s.isEmpty, 'isEmpty', isTrue),
    ],
  );
});
```

## Widget Testing

### Canvas Widget Tests

```dart
group('SignatureCanvas', () {
  testWidgets('should show placeholder when empty', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: WorkspaceCubit(saveUseCase: mockSaveUseCase),
          child: const SignatureCanvas(),
        ),
      ),
    );
    expect(find.byType(PlaceholderWidget), findsOneWidget);
  });

  testWidgets('should hide placeholder when strokes exist', (tester) async {
    final cubit = WorkspaceCubit(saveUseCase: mockSaveUseCase);
    cubit.addStroke(fakeStroke);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const SignatureCanvas(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(PlaceholderWidget), findsNothing);
  });
});
```

### Action Row Tests

```dart
group('WorkspaceActionRow', () {
  testWidgets('should disable save button when canvas empty', (tester) async {
    // Setup empty state cubit
    // Verify save button is disabled
  });

  testWidgets('should enable save button when canvas dirty', (tester) async {
    // Setup dirty state cubit
    // Verify save button is enabled
  });
});
```

## Testing Best Practices

### Do's

- Gunakan `--reporter=expanded` untuk output detail
- Test **semua state transitions** pada Cubit
- Mock dependencies via `mocktail` (bukan `mockito` — tanpa codegen)
- Gunakan `setUp` / `tearDown` untuk test lifecycle
- Test edge cases: empty canvas, empty filename, permission denied
- Verifikasi domain layer **tanpa** Flutter imports

### Don'ts

- Jangan test implementation detail — test **behavior**
- Jangan skip `tearDown` pada Cubit tests (`cubit.close()`)
- Jangan gunakan real platform channels di unit tests
- Jangan hardcode warna di widget tests — gunakan theme

### Coverage Targets

| Layer                 | Target | Rationale                             |
| --------------------- | ------ | ------------------------------------- |
| Domain                | 95%+   | Pure business rules, mudah di-test    |
| Application           | 90%+   | Use case logic kritis                 |
| Presentation (Cubit)  | 90%+   | State transitions harus terverifikasi |
| Presentation (Widget) | 80%+   | UI rendering dan interaction          |
| Infrastructure        | 70%+   | Platform adapter, perlu mock channels |

## Running Tests

```bash
# All tests
flutter test --reporter=expanded

# Specific feature
flutter test test/src/features/signature_workspace/ --reporter=expanded

# With coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html

# Single file
flutter test test/src/features/signature_workspace/domain/file_name_test.dart
```

## Related Documents

- [Architecture Patterns](ARCHITECTURE_PATTERNS.md) — Layer responsibilities
- [Development Workflow](DEVELOPMENT_WORKFLOW.md) — Code quality checklist
- [Execution Workflow](EXECUTION_WORKFLOW.md) — Checkpoint gates
