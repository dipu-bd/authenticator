import '../../vault/application/app_controller.dart';

Future<int?> restoreBackup(
  AppController vault,
  Future<String?> Function() pickFile,
  Future<String?> Function() requestPin,
) async {
  final blob = await pickFile();
  if (blob == null || !vault.isUnlocked) return null;
  var accounts = vault.decodeBackup(blob);
  if (accounts == null) {
    final pin = await requestPin();
    if (pin == null || !vault.isUnlocked) return null;
    accounts = vault.decodeBackup(blob, pin: pin);
  }
  if (accounts == null) throw const FormatException('Cannot decrypt backup');
  return vault.importAccounts(accounts);
}
