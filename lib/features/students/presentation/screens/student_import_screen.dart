import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/students/data/students_repository.dart';
import 'package:itqan/features/students/domain/models/student_import_row.dart';
import 'package:itqan/features/students/domain/services/student_import_parser.dart';
import 'package:itqan/features/students/presentation/providers/students_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';

enum _ImportFilter { all, valid, errors }

class StudentImportScreen extends ConsumerStatefulWidget {
  const StudentImportScreen({super.key});

  @override
  ConsumerState<StudentImportScreen> createState() =>
      _StudentImportScreenState();
}

class _StudentImportScreenState extends ConsumerState<StudentImportScreen> {
  String? _fileName;
  List<StudentImportRow> _parsedRows = [];
  bool _isParsing = false;
  bool _isImporting = false;
  _ImportFilter _currentFilter = _ImportFilter.all;

  Future<Map<String, String>> _getClassMap() async {
    final classes = await ref.read(teacherAssignedClassesProvider.future);
    return {for (final c in classes) c.name: c.id};
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context)!;

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        if (mounted) {
          AppSnackBar.showTopError(context, message: l10n.errorParsingFile);
        }
        return;
      }

      setState(() {
        _isParsing = true;
        _fileName = file.name;
      });

      final classMap = await _getClassMap();
      final ext = file.extension?.toLowerCase() ?? '';
      List<StudentImportRow> rows;

      if (ext == 'csv') {
        rows = StudentImportParser.parseCsvBytes(bytes, classMap);
      } else {
        rows = StudentImportParser.parseExcelBytes(bytes, classMap);
      }

      if (mounted) {
        setState(() {
          _parsedRows = rows;
          _isParsing = false;
          _currentFilter = _ImportFilter.all;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isParsing = false);
        AppSnackBar.showTopError(
          context,
          message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
        );
      }
    }
  }

  Future<void> _confirmImport() async {
    final l10n = AppLocalizations.of(context)!;
    final validRows = _parsedRows.where((r) => r.isValid).toList();
    if (validRows.isEmpty) return;

    setState(() => _isImporting = true);

    try {
      final insertData = validRows.map((r) => r.toDatabaseMap()).toList();
      final count = await ref
          .read(studentsRepositoryProvider)
          .bulkImportStudents(insertData);

      if (mounted) {
        await ref.read(studentsNotifierProvider.notifier).refresh();
        if (!mounted) return;

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppTheme.primaryGreen,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(l10n.importSuccessDialogTitle),
              ],
            ),
            content: Text(l10n.importSuccessDialogMessage(count)),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Back to students list
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(96, 48),
                ),
                child: Text(l10n.confirm),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isImporting = false);
        AppSnackBar.showTopError(
          context,
          message: NetworkErrorMapper.toArabicMessage(e, l10n: l10n),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final validCount = _parsedRows.where((r) => r.isValid).length;
    final errorCount = _parsedRows.where((r) => !r.isValid).length;

    final displayedRows = _parsedRows.where((r) {
      switch (_currentFilter) {
        case _ImportFilter.all:
          return true;
        case _ImportFilter.valid:
          return r.isValid;
        case _ImportFilter.errors:
          return !r.isValid;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importScreenTitle)),
      body: Column(
        children: [
          // Header / Instruction area
          if (_parsedRows.isEmpty) ...[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  color: AppTheme.primaryGreen,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.importInstructionsTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppTheme.primaryGreenDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.importInstructionsBody,
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _InstructionItem(
                              title: l10n.colFullNameDesc,
                              isRequired: true,
                            ),
                            _InstructionItem(title: l10n.colBirthDateDesc),
                            _InstructionItem(title: l10n.colGuardianNameDesc),
                            _InstructionItem(title: l10n.colGuardianPhoneDesc),
                            _InstructionItem(title: l10n.colClassNameDesc),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _isParsing ? null : _pickFile,
                        icon: _isParsing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(Icons.file_upload_outlined, size: 22),
                        label: Text(
                          l10n.selectFileButton,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(260, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            // File summary and stats bar
            Container(
              color: colorScheme.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.insert_drive_file_outlined,
                        color: AppTheme.primaryGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _fileName ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _isImporting ? null : _pickFile,
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(
                          l10n.changeFile,
                          style: const TextStyle(fontSize: 12),
                        ),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(60, 48),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Counts summary
                  Row(
                    children: [
                      _StatChip(
                        label: l10n.totalRows(_parsedRows.length),
                        color: colorScheme.onSurfaceVariant,
                        bgColor: colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(width: 8),
                      _StatChip(
                        label: l10n.validRows(validCount),
                        color: AppTheme.primaryGreenDark,
                        bgColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                      ),
                      const SizedBox(width: 8),
                      _StatChip(
                        label: l10n.invalidRows(errorCount),
                        color: Colors.red.shade700,
                        bgColor: Colors.red.shade50,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Filter Segmented
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(l10n.filterAll(_parsedRows.length)),
                          selected: _currentFilter == _ImportFilter.all,
                          selectedColor: AppTheme.primaryGreen,
                          labelStyle: TextStyle(
                            color: _currentFilter == _ImportFilter.all
                                ? Colors.white
                                : colorScheme.onSurface,
                          ),
                          onSelected: (_) => setState(
                            () => _currentFilter = _ImportFilter.all,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(l10n.filterValid(validCount)),
                          selected: _currentFilter == _ImportFilter.valid,
                          selectedColor: AppTheme.primaryGreen,
                          labelStyle: TextStyle(
                            color: _currentFilter == _ImportFilter.valid
                                ? Colors.white
                                : colorScheme.onSurface,
                          ),
                          onSelected: (_) => setState(
                            () => _currentFilter = _ImportFilter.valid,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(l10n.filterErrors(errorCount)),
                          selected: _currentFilter == _ImportFilter.errors,
                          selectedColor: Colors.red.shade700,
                          labelStyle: TextStyle(
                            color: _currentFilter == _ImportFilter.errors
                                ? Colors.white
                                : colorScheme.onSurface,
                          ),
                          onSelected: (_) => setState(
                            () => _currentFilter = _ImportFilter.errors,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Preview List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: displayedRows.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final row = displayedRows[index];
                  return _ImportRowCard(row: row);
                },
              ),
            ),

            // Bottom Confirmation Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: ElevatedButton.icon(
                  onPressed: validCount == 0 || _isImporting
                      ? null
                      : _confirmImport,
                  icon: _isImporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.check_circle_rounded),
                  label: Text(
                    _isImporting
                        ? l10n.importingInProgress
                        : l10n.confirmImportButton(validCount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InstructionItem extends StatelessWidget {
  final String title;
  final bool isRequired;

  const _InstructionItem({required this.title, this.isRequired = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            isRequired
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 16,
            color: isRequired ? AppTheme.primaryGreen : Colors.grey.shade500,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isRequired ? FontWeight.bold : FontWeight.normal,
                color: isRequired
                    ? AppTheme.primaryGreenDark
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const _StatChip({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ImportRowCard extends StatelessWidget {
  final StudentImportRow row;

  const _ImportRowCard({required this.row});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('yyyy/MM/dd');

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: row.isValid
              ? colorScheme.outlineVariant
              : colorScheme.error.withValues(alpha: 0.5),
          width: row.isValid ? 1 : 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Row number
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    l10n.rowNumberLabel(row.rowNumber),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Name
                Expanded(
                  child: Text(
                    row.fullName.isNotEmpty
                        ? row.fullName
                        : l10n.missingNamePlaceholder,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: row.fullName.isNotEmpty
                          ? AppTheme.primaryGreenDark
                          : Colors.red.shade700,
                    ),
                  ),
                ),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: row.isValid
                        ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: row.isValid
                          ? AppTheme.primaryGreen.withValues(alpha: 0.3)
                          : Colors.red.shade300,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        row.isValid
                            ? Icons.check_circle_rounded
                            : Icons.error_rounded,
                        size: 14,
                        color: row.isValid
                            ? AppTheme.primaryGreen
                            : Colors.red.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        row.isValid ? l10n.statusValid : l10n.statusError,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: row.isValid
                              ? AppTheme.primaryGreenDark
                              : Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Metadata row: Birth Date, Class, Guardian
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                if (row.parsedBirthDate != null)
                  _MetaItem(
                    icon: Icons.cake_outlined,
                    label: dateFormat.format(row.parsedBirthDate!),
                  )
                else if (row.rawBirthDate != null &&
                    row.rawBirthDate!.isNotEmpty)
                  _MetaItem(
                    icon: Icons.cake_outlined,
                    label: row.rawBirthDate!,
                    isError: true,
                  ),
                if (row.className != null && row.className!.isNotEmpty)
                  _MetaItem(
                    icon: Icons.school_outlined,
                    label: row.className!,
                    isError: row.resolvedClassId == null,
                  )
                else
                  _MetaItem(
                    icon: Icons.school_outlined,
                    label: l10n.unassignedClass,
                  ),
                if (row.guardianName != null && row.guardianName!.isNotEmpty)
                  _MetaItem(
                    icon: Icons.family_restroom_rounded,
                    label: row.guardianName!,
                  ),
                if (row.guardianPhone != null && row.guardianPhone!.isNotEmpty)
                  _MetaItem(
                    icon: Icons.phone_outlined,
                    label: row.guardianPhone!,
                  ),
              ],
            ),

            // Error messages report for this row
            if (row.errors.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: row.errors
                      .map(
                        (err) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 6,
                                color: Colors.red.shade700,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  err,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red.shade900,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isError;

  const _MetaItem({
    required this.icon,
    required this.label,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isError ? Colors.red.shade700 : Colors.grey.shade700;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: isError ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
