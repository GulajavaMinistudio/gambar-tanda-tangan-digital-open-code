import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../cubit/workspace_cubit.dart';
import '../cubit/workspace_state.dart';

/// Durasi auto-dismiss feedback pasca-simpan (TASK-034).
const Duration _kAutoDismissDuration = Duration(seconds: 4);

/// Inline status region untuk menampilkan feedback pasca-simpan (TASK-032).
///
/// Ditampilkan di bawah canvas hanya saat [WorkspaceStatus.saveSuccess] atau
/// [WorkspaceStatus.saveFailure] (TASK-033). Otomatis memanggil
/// [WorkspaceCubit.dismissFeedback] setelah [_kAutoDismissDuration] (TASK-034).
///
/// Layout: [AnimatedSwitcher] → [Container] berisi ikon + teks feedback.
/// Success: background `primaryContainer`, ikon check.
/// Failure: background `errorContainer`, ikon error.
class InlineStatusRegion extends StatefulWidget {
  const InlineStatusRegion({super.key});

  @override
  State<InlineStatusRegion> createState() => _InlineStatusRegionState();
}

class _InlineStatusRegionState extends State<InlineStatusRegion> {
  Timer? _autoDismissTimer;

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoDismiss(BuildContext context) {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = Timer(_kAutoDismissDuration, () {
      if (context.mounted) {
        context.read<WorkspaceCubit>().dismissFeedback();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkspaceCubit, WorkspaceState>(
      // Rebuild hanya ketika status atau feedbackMessage berubah.
      listenWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.feedbackMessage != curr.feedbackMessage,
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.feedbackMessage != curr.feedbackMessage,
      listener: (context, state) {
        // TASK-034: jadwalkan auto-dismiss saat feedback muncul.
        if (state.status == WorkspaceStatus.saveSuccess ||
            state.status == WorkspaceStatus.saveFailure) {
          _scheduleAutoDismiss(context);
        } else {
          // Batal jika status berubah (misal user clear canvas duluan).
          _autoDismissTimer?.cancel();
        }
      },
      builder: (context, state) {
        final isSuccess = state.status == WorkspaceStatus.saveSuccess;
        final isFailure = state.status == WorkspaceStatus.saveFailure;
        final showRegion = isSuccess || isFailure;

        // TASK-032: AnimatedSwitcher untuk transisi halus.
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: showRegion
              ? _StatusBanner(
                  key: ValueKey(state.status),
                  isSuccess: isSuccess,
                  message: state.feedbackMessage ?? '',
                  onDismiss: () {
                    context.read<WorkspaceCubit>().dismissFeedback();
                  },
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}

/// Banner konten untuk success / failure (TASK-033).
///
/// Tidak dimaksudkan untuk digunakan di luar [InlineStatusRegion].
class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    super.key,
    required this.isSuccess,
    required this.message,
    required this.onDismiss,
  });

  final bool isSuccess;
  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // TASK-033: warna background & ikon berdasarkan status.
    final backgroundColor = isSuccess
        ? colorScheme.primaryContainer
        : colorScheme.errorContainer;
    final foregroundColor = isSuccess
        ? colorScheme.onPrimaryContainer
        : colorScheme.onErrorContainer;
    final icon = isSuccess ? Icons.check_circle_outline : Icons.error_outline;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadius.card,
        ),
        child: Row(
          children: [
            Icon(icon, color: foregroundColor, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: foregroundColor),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            // Tombol dismiss manual (TASK-034).
            GestureDetector(
              onTap: onDismiss,
              child: Icon(Icons.close, size: 18, color: foregroundColor),
            ),
          ],
        ),
      ),
    );
  }
}
