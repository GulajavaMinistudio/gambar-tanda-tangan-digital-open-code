import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/result/result_types.dart';
import '../../application/dtos/dtos.dart';
import '../../application/save_signature_use_case.dart';
import '../../domain/export_format.dart';
import '../cubit/workspace_cubit.dart';

/// Modal bottom sheet untuk menyimpan tanda tangan ke perangkat (Plan 11).
///
/// Menampilkan form berisi:
/// - Title "Simpan Tanda Tangan" + subtitle
/// - `TextFormField` untuk nama file (TASK-003)
/// - `RadioListTile<ExportFormat>` untuk pilihan JPG/PNG (TASK-004)
/// - Button row: "Batal" + "Simpan" (TASK-005)
///
/// Parameter:
/// - [cubit]: [WorkspaceCubit] instance untuk state machine transitions
/// - [saveUseCase]: [SaveSignatureUseCase] untuk orkestrasi save pipeline
///   (termasuk canvas capture via [ImageExporter])
class SaveSignatureSheet extends StatefulWidget {
  const SaveSignatureSheet({
    super.key,
    required this.cubit,
    required this.saveUseCase,
  });

  /// Cubit workspace untuk transisi state machine.
  final WorkspaceCubit cubit;

  /// Use case untuk orkestrasi save pipeline.
  final SaveSignatureUseCase saveUseCase;

  @override
  State<SaveSignatureSheet> createState() => _SaveSignatureSheetState();
}

class _SaveSignatureSheetState extends State<SaveSignatureSheet> {
  final _formKey = GlobalKey<FormState>();
  final _fileNameController = TextEditingController();
  final _fileNameFocusNode = FocusNode();

  ExportFormat _selectedFormat = ExportFormat.jpg;
  bool _isSaving = false;

  @override
  void dispose() {
    _fileNameController.dispose();
    _fileNameFocusNode.dispose();
    super.dispose();
  }

  // ── Save pipeline ─────────────────────────────────────────────────────────

  Future<void> _onSavePressed() async {
    // TASK-015: (a) Validate form — jika gagal, return.
    if (!_formKey.currentState!.validate()) return;

    // (b) startSaving + set _isSaving.
    widget.cubit.startSaving();
    setState(() => _isSaving = true);

    // TASK-017: Buat request DTO dan panggil use case.
    // Use case mengorkestrasi: validate filename → permission → canvas capture
    // (via ImageExporter) → collision resolve → save ke storage.
    final request = SaveSignatureRequest(
      rawFileName: _fileNameController.text.trim(),
      exportFormat: _selectedFormat,
    );

    final result = await widget.saveUseCase.execute(request);

    // TASK-018: Handle result.
    if (!mounted) return;

    switch (result) {
      case Success(:final data):
        widget.cubit.saveCompleted('Tersimpan sebagai ${data.finalFileName}');
        Navigator.pop(context);
      case Failure(:final reason):
        widget.cubit.saveFailed('Gagal menyimpan: $reason');
        setState(() => _isSaving = false);
        Navigator.pop(context);
    }
  }

  void _onCancelPressed() {
    widget.cubit.closeSaveDialog();
    Navigator.pop(context);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // TASK-007/008: PopScope intercept dismiss saat saving.
    return PopScope(
      canPop: !_isSaving,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Center(
          // TASK-006: ConstrainedBox 560dp untuk tablet portrait.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // TASK-002 (a): Title.
                    Text(
                      'Simpan Tanda Tangan',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    // TASK-002 (b): Subtitle.
                    Text(
                      'Simpan hasil ke perangkat Android Anda',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // TASK-003: TextFormField nama file.
                    TextFormField(
                      controller: _fileNameController,
                      focusNode: _fileNameFocusNode,
                      decoration: const InputDecoration(
                        labelText: 'Nama file',
                        hintText: 'Contoh: tanda_tangan_saya',
                      ),
                      enabled: !_isSaving,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama file wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // TASK-004: Format selector.
                    Text('Format', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    RadioGroup<ExportFormat>(
                      groupValue: _selectedFormat,
                      onChanged: (value) {
                        if (value != null && !_isSaving) {
                          setState(() => _selectedFormat = value);
                        }
                      },
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<ExportFormat>(
                            title: Text('JPG — latar putih'),
                            value: ExportFormat.jpg,
                          ),
                          RadioListTile<ExportFormat>(
                            title: Text('PNG — latar transparan'),
                            value: ExportFormat.png,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // TASK-005: Button row.
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        TextButton(
                          // TASK-008: disable Batal saat saving.
                          onPressed: _isSaving ? null : _onCancelPressed,
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          onPressed: _isSaving ? null : _onSavePressed,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Simpan'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }
}
