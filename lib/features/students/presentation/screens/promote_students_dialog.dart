import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/features/classes/presentation/providers/classes_provider.dart';
import 'package:itqan/features/students/data/student_profile_repository.dart';
import 'package:itqan/l10n/app_localizations.dart';

class PromoteStudentsDialog extends ConsumerStatefulWidget {
  final List<String> studentIds;
  final String? studentName;
  final String? currentClassId;

  const PromoteStudentsDialog({
    super.key,
    required this.studentIds,
    this.studentName,
    this.currentClassId,
  });

  @override
  ConsumerState<PromoteStudentsDialog> createState() =>
      _PromoteStudentsDialogState();
}

class _PromoteStudentsDialogState extends ConsumerState<PromoteStudentsDialog> {
  String? _selectedTargetClassId;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classesState = ref.watch(classesNotifierProvider);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.arrow_upward_rounded, color: AppTheme.primaryGreen),
          const SizedBox(width: 8),
          Text(
            widget.studentIds.length == 1
                ? l10n.promoteStudentAction
                : l10n.promoteStudentsTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.studentName != null) ...[
              Text(
                l10n.studentWithColon(widget.studentName!),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
            ] else ...[
              Text(
                l10n.selectedStudentsCount(widget.studentIds.length),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
            ],

            Text(
              l10n.selectTargetClass,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),

            classesState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Text(
                NetworkErrorMapper.toArabicMessage(err, l10n: l10n),
                style: const TextStyle(color: Colors.red),
              ),
              data: (classList) {
                final eligibleClasses = classList
                    .where((c) => c.isActive && c.id != widget.currentClassId)
                    .toList();

                if (eligibleClasses.isEmpty) {
                  return Text(
                    l10n.noOtherClassesAvailableForPromotion,
                    style: const TextStyle(color: Colors.orange),
                  );
                }

                return DropdownButtonFormField<String>(
                  initialValue: _selectedTargetClassId,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  hint: Text(l10n.selectTargetClassHint),
                  items: eligibleClasses.map((c) {
                    return DropdownMenuItem<String>(
                      value: c.id,
                      child: Text(
                        l10n.classLevelOrderLabel(c.name, c.levelOrder),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedTargetClassId = val;
                      _errorMessage = null;
                    });
                  },
                );
              },
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: (_isLoading || _selectedTargetClassId == null)
              ? null
              : () async {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });

                  try {
                    final repo = ref.read(studentProfileRepositoryProvider);
                    final count = await repo.promoteStudents(
                      widget.studentIds,
                      _selectedTargetClassId!,
                    );

                    if (context.mounted) {
                      Navigator.of(context).pop(true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.studentsPromotedSuccess(count)),
                          backgroundColor: AppTheme.primaryGreen,
                        ),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;
                    setState(() {
                      _errorMessage = NetworkErrorMapper.toArabicMessage(
                        e,
                        l10n: l10n,
                      );
                      _isLoading = false;
                    });
                  }
                },
          child: _isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.confirmPromote),
        ),
      ],
    );
  }
}
