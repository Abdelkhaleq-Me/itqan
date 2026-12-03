import 'package:flutter/material.dart';
import 'package:itqan/core/theme/app_theme.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/features/app_update/presentation/providers/app_update_provider.dart';
import 'package:itqan/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateDialog extends StatelessWidget {
  final AppUpdateInfo updateInfo;

  const AppUpdateDialog({super.key, required this.updateInfo});

  static Future<void> show(BuildContext context, AppUpdateInfo info) async {
    await showDialog(
      context: context,
      barrierDismissible: !info.isMandatory,
      builder: (ctx) => AppUpdateDialog(updateInfo: info),
    );
  }

  Future<void> _launchDownloadUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      if (context.mounted) {
        final l10n = AppLocalizations.of(context);
        AppSnackBar.showTopError(
          context,
          message:
              l10n?.urlLaunchError ??
              l10n?.errorUnknown ??
              'تعذر فتح الرابط المطلوب',
        );
      }
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        final l10n = AppLocalizations.of(context);
        AppSnackBar.showTopError(
          context,
          message:
              l10n?.urlLaunchError ??
              l10n?.errorUnknown ??
              'تعذر فتح الرابط المطلوب',
        );
      }
    } catch (_) {
      if (context.mounted) {
        final l10n = AppLocalizations.of(context);
        AppSnackBar.showTopError(
          context,
          message:
              l10n?.urlLaunchError ??
              l10n?.errorUnknown ??
              'تعذر فتح الرابط المطلوب',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final release = updateInfo.release;
    if (release == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final isMandatory = updateInfo.isMandatory;

    return PopScope(
      canPop: !isMandatory,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMandatory
                      ? Colors.red.withValues(alpha: 0.1)
                      : AppTheme.primaryGreen.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isMandatory
                      ? Icons.system_update_rounded
                      : Icons.new_releases_rounded,
                  color: isMandatory ? Colors.red : AppTheme.primaryGreen,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isMandatory
                      ? l10n.updateRequiredTitle
                      : l10n.updateAvailableTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? colorScheme.surfaceContainerHighest
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.currentVersionLabel(updateInfo.currentVersion),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? colorScheme.onSurfaceVariant
                              : Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        l10n.newVersionLabel(release.versionName),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? colorScheme.primary
                              : AppTheme.primaryGreenDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (isMandatory) ...[
                  Text(
                    l10n.updateMandatoryNotice,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.red.shade800,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (release.notes != null &&
                    release.notes!.trim().isNotEmpty) ...[
                  Text(
                    l10n.whatsNewInUpdate,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreenDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Text(
                      release.notes!.trim(),
                      style: const TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (!isMandatory)
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(minimumSize: const Size(80, 48)),
                child: Text(l10n.updateLaterButton),
              ),
            FilledButton.icon(
              onPressed: () => _launchDownloadUrl(context, release.apkUrl),
              style: FilledButton.styleFrom(
                backgroundColor: isMandatory
                    ? Colors.red.shade700
                    : AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                minimumSize: const Size(120, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.download_rounded, size: 20),
              label: Text(
                l10n.updateNowButton,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
