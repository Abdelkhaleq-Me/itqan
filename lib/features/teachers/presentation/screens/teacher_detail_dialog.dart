import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/features/teachers/domain/models/teacher_model.dart';
import 'package:itqan/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class TeacherDetailDialog extends StatelessWidget {
  final TeacherModel teacher;

  const TeacherDetailDialog({super.key, required this.teacher});

  static Future<void> show(BuildContext context, TeacherModel teacher) {
    return showDialog<void>(
      context: context,
      builder: (_) => TeacherDetailDialog(teacher: teacher),
    );
  }

  String _formatWhatsappNumber(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) {
      // Default Algeria country code 213 if starting with 0
      digits = '213${digits.substring(1)}';
    }
    return digits;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final effectiveWhatsapp = teacher.whatsapp ?? teacher.phone;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Avatar & Name Header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: colorScheme.primary.withValues(
                      alpha: 0.15,
                    ),
                    backgroundImage:
                        teacher.avatarUrl != null &&
                            teacher.avatarUrl!.isNotEmpty
                        ? NetworkImage(teacher.avatarUrl!)
                        : null,
                    child:
                        teacher.avatarUrl == null || teacher.avatarUrl!.isEmpty
                        ? Icon(
                            Icons.person_rounded,
                            size: 44,
                            color: colorScheme.primary,
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    teacher.fullName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '@${teacher.username}',
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Bio
            if (teacher.bio != null && teacher.bio!.trim().isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? colorScheme.surfaceContainerHighest
                      : colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Text(
                  teacher.bio!,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Assigned Classes
            Text(
              l10n.assignedClassesTitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            if (teacher.assignedClasses.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: teacher.assignedClasses.map((c) {
                  return Chip(
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                    side: BorderSide(
                      color: colorScheme.primary.withValues(alpha: 0.25),
                    ),
                    label: Text(
                      c.className,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  l10n.noClassesAssigned,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFFFFB74D)
                        : Colors.orange.shade800,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Quick Contact Buttons
            Row(
              children: [
                // Phone Call Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        teacher.phone != null &&
                            teacher.phone!.trim().isNotEmpty
                        ? () => launchUrl(
                            Uri.parse('tel:${teacher.phone!.trim()}'),
                          )
                        : null,
                    icon: const Icon(Icons.call, size: 18),
                    label: Text(l10n.callTeacherButton),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      minimumSize: const Size(0, AppTouchTargets.minTarget),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // WhatsApp Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        effectiveWhatsapp != null &&
                            effectiveWhatsapp.trim().isNotEmpty
                        ? () {
                            final formatted = _formatWhatsappNumber(
                              effectiveWhatsapp.trim(),
                            );
                            launchUrl(
                              Uri.parse('https://wa.me/$formatted'),
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        : null,
                    icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                    label: Text(l10n.whatsappButton),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      minimumSize: const Size(0, AppTouchTargets.minTarget),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
