import 'package:material_ui/material_ui.dart';

import '../../../app/app_scope.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/toast.dart';
import '../application/restore_backup.dart';
import '../data/backup_file.dart';
import 'export_vault_sheet.dart';
import 'pin_prompt.dart';

void showBackupActions(BuildContext context) {
  final theme = AppScope.themeOf(context);
  showExportSheet(
    context: context,
    theme: theme,
    count: AppScope.appOf(context).count,
    onExport: () => _exportToFile(context, theme),
    onImport: () => _importFromFile(context, theme),
  );
}

Future<void> _exportToFile(BuildContext context, AppTheme theme) async {
  final app = AppScope.appOf(context);
  final blob = app.exportEncrypted();
  if (blob == null) return;
  try {
    final ok = await BackupFile.exportBlob(blob);
    if (context.mounted && ok) {
      showAppToast(context, theme, 'Backup sent to the file picker');
    }
  } catch (_) {
    if (context.mounted) showAppToast(context, theme, 'Export failed');
  }
}

Future<void> _importFromFile(BuildContext context, AppTheme theme) async {
  final app = AppScope.appOf(context);
  final int? added;
  try {
    added = await restoreBackup(
      app,
      BackupFile.importBlob,
      () async => context.mounted ? askBackupPin(context, theme) : null,
    );
  } on FormatException {
    if (context.mounted) {
      showAppToast(context, theme, 'Wrong PIN or corrupt file');
    }
    return;
  } catch (_) {
    if (context.mounted) {
      showAppToast(context, theme, 'Could not restore the backup');
    }
    return;
  }
  if (added == null) return;
  if (context.mounted) {
    showAppToast(
      context,
      theme,
      'Imported $added ${added == 1 ? 'account' : 'accounts'}',
    );
  }
}
