import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/cubit/workspace_cubit.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/cubit/workspace_state.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/model/stroke_path.dart';

class _MockStateListener extends Mock {
  void call(WorkspaceState state);
}

void main() {
  const black = Color(0xFF000000);
  const red = Colors.red;
  const firstPoint = Offset(10, 20);
  const secondPoint = Offset(30, 40);
  const savedStroke = StrokePath(
    points: [firstPoint, secondPoint],
    color: black,
    strokeWidth: 3.0,
  );

  setUpAll(() {
    registerFallbackValue(const WorkspaceState.initial());
  });

  group('WorkspaceCubit', () {
    test('initial state: empty, strokes kosong, activeColor hitam', () {
      final cubit = WorkspaceCubit();

      expect(cubit.state, const WorkspaceState.initial());
      expect(cubit.state.status, WorkspaceStatus.empty);
      expect(cubit.state.strokes, isEmpty);
      expect(cubit.state.currentStroke, isNull);
      expect(cubit.state.activeColor, black);
      expect(cubit.state.feedbackMessage, isNull);

      cubit.close();
    });

    blocTest<WorkspaceCubit, WorkspaceState>(
      'startStroke → updateStroke → endStroke menghasilkan dirty dengan 1 stroke',
      build: WorkspaceCubit.new,
      act: (cubit) {
        cubit.startStroke(firstPoint);
        cubit.updateStroke(secondPoint);
        cubit.endStroke();
      },
      expect: () => [
        const WorkspaceState(
          strokes: [],
          currentStroke: StrokePath(
            points: [firstPoint],
            color: black,
            strokeWidth: 3.0,
          ),
          activeColor: black,
          status: WorkspaceStatus.empty,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [],
          currentStroke: StrokePath(
            points: [firstPoint, secondPoint],
            color: black,
            strokeWidth: 3.0,
          ),
          activeColor: black,
          status: WorkspaceStatus.empty,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [
            StrokePath(
              points: [firstPoint, secondPoint],
              color: black,
              strokeWidth: 3.0,
            ),
          ],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.dirty,
          feedbackMessage: null,
        ),
      ],
    );

    blocTest<WorkspaceCubit, WorkspaceState>(
      'changeColor mengubah activeColor tanpa mengubah warna stroke lama',
      build: WorkspaceCubit.new,
      act: (cubit) {
        cubit.startStroke(firstPoint);
        cubit.updateStroke(secondPoint);
        cubit.endStroke();
        cubit.changeColor(red);
      },
      expect: () => [
        const WorkspaceState(
          strokes: [],
          currentStroke: StrokePath(
            points: [firstPoint],
            color: black,
            strokeWidth: 3.0,
          ),
          activeColor: black,
          status: WorkspaceStatus.empty,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [],
          currentStroke: StrokePath(
            points: [firstPoint, secondPoint],
            color: black,
            strokeWidth: 3.0,
          ),
          activeColor: black,
          status: WorkspaceStatus.empty,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.dirty,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: red,
          status: WorkspaceStatus.dirty,
          feedbackMessage: null,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.activeColor, red);
        expect(cubit.state.strokes.single.color, black);
      },
    );

    blocTest<WorkspaceCubit, WorkspaceState>(
      'clearCanvas saat dirty mereset ke empty dan mengosongkan strokes',
      build: WorkspaceCubit.new,
      seed: () => const WorkspaceState(
        strokes: [savedStroke],
        currentStroke: null,
        activeColor: black,
        status: WorkspaceStatus.dirty,
        feedbackMessage: null,
      ),
      act: (cubit) => cubit.clearCanvas(),
      expect: () => [const WorkspaceState.initial()],
    );

    blocTest<WorkspaceCubit, WorkspaceState>(
      'openSaveDialog saat dirty lalu closeSaveDialog kembali ke dirty',
      build: WorkspaceCubit.new,
      seed: () => const WorkspaceState(
        strokes: [savedStroke],
        currentStroke: null,
        activeColor: black,
        status: WorkspaceStatus.dirty,
        feedbackMessage: null,
      ),
      act: (cubit) {
        cubit.openSaveDialog();
        cubit.closeSaveDialog();
      },
      expect: () => [
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.saveDialogOpen,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.dirty,
          feedbackMessage: null,
        ),
      ],
    );

    blocTest<WorkspaceCubit, WorkspaceState>(
      'startSaving → saveCompleted → dismissFeedback menjaga strokes tetap ada',
      build: WorkspaceCubit.new,
      seed: () => const WorkspaceState(
        strokes: [savedStroke],
        currentStroke: null,
        activeColor: black,
        status: WorkspaceStatus.saveDialogOpen,
        feedbackMessage: null,
      ),
      act: (cubit) {
        cubit.startSaving();
        cubit.saveCompleted('file.jpg');
        cubit.dismissFeedback();
      },
      expect: () => [
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.saving,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.saveSuccess,
          feedbackMessage: 'file.jpg',
        ),
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.dirty,
          feedbackMessage: null,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.strokes, [savedStroke]);
      },
    );

    blocTest<WorkspaceCubit, WorkspaceState>(
      'startSaving → saveFailed menjaga strokes tetap ada',
      build: WorkspaceCubit.new,
      seed: () => const WorkspaceState(
        strokes: [savedStroke],
        currentStroke: null,
        activeColor: black,
        status: WorkspaceStatus.saveDialogOpen,
        feedbackMessage: null,
      ),
      act: (cubit) {
        cubit.startSaving();
        cubit.saveFailed('Permission denied');
      },
      expect: () => [
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.saving,
          feedbackMessage: null,
        ),
        const WorkspaceState(
          strokes: [savedStroke],
          currentStroke: null,
          activeColor: black,
          status: WorkspaceStatus.saveFailure,
          feedbackMessage: 'Permission denied',
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.strokes, [savedStroke]);
      },
    );

    test(
      'guard clearCanvas dan openSaveDialog saat empty tidak mengubah state',
      () async {
        final cubit = WorkspaceCubit();
        final listener = _MockStateListener();
        final subscription = cubit.stream.listen(listener.call);

        cubit.clearCanvas();
        cubit.openSaveDialog();
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state, const WorkspaceState.initial());
        verifyNever(() => listener(any()));

        await subscription.cancel();
        await cubit.close();
      },
    );
  });
}
