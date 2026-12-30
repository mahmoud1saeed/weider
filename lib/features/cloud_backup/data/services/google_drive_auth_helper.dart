import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:weider/features/cloud_backup/data/services/bearer_auth_client.dart';
import 'package:weider/features/cloud_backup/domain/entities/backup_exception.dart';

enum SessionRestoreStatus { restored, unauthenticated, unavailable }

class SessionRestoreResult {
  const SessionRestoreResult._(this.status, {this.account});

  const SessionRestoreResult.restored(GoogleSignInAccount account)
    : this._(SessionRestoreStatus.restored, account: account);

  const SessionRestoreResult.unauthenticated()
    : this._(SessionRestoreStatus.unauthenticated);

  const SessionRestoreResult.unavailable()
    : this._(SessionRestoreStatus.unavailable);

  final SessionRestoreStatus status;
  final GoogleSignInAccount? account;
}

class GoogleDriveAuthHelper {
  static const String _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const List<String> scopes = <String>[drive.DriveApi.driveAppdataScope];

  bool _initialized = false;
  GoogleSignInAccount? _account;

  GoogleSignInAccount? get currentAccount => _account;
  String? get currentEmail => _account?.email;
  bool get isSignedIn => _account != null;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    );
    _initialized = true;
  }

  Future<SessionRestoreResult> tryRestoreSessionResult() async {
    try {
      await _ensureInitialized();
      final attempt = GoogleSignIn.instance.attemptLightweightAuthentication();
      final account = attempt == null ? null : await attempt;
      if (account == null) {
        _account = null;
        return const SessionRestoreResult.unauthenticated();
      }
      _account = account;
      return SessionRestoreResult.restored(account);
    } catch (_) {
      // Offline or transient platform failure: caller keeps cached session.
      return const SessionRestoreResult.unavailable();
    }
  }

  Future<GoogleSignInAccount?> tryRestoreSession() async =>
      (await tryRestoreSessionResult()).account;

  Future<GoogleSignInAccount> signIn() async {
    await _ensureInitialized();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      await account.authorizationClient.authorizeScopes(scopes);
      _account = account;
      return account;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const BackupException('تم إلغاء تسجيل الدخول بحساب Google.');
      }
      throw BackupException('تعذّر تسجيل الدخول بحساب Google.', cause: e);
    } catch (e) {
      throw BackupException('تعذّر تسجيل الدخول بحساب Google.', cause: e);
    }
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await GoogleSignIn.instance.signOut();
    _account = null;
  }

  Future<bool> hasSilentAuthorization() async {
    final account = _account;
    if (account == null) return false;
    final auth = await account.authorizationClient.authorizationForScopes(
      scopes,
    );
    return auth != null;
  }

  Future<T> withDriveApi<T>(
    Future<T> Function(drive.DriveApi api) action, {
    required bool interactive,
  }) async {
    final account = _account;
    if (account == null) {
      throw const BackupException('يرجى تسجيل الدخول بحساب Google أولاً.');
    }
    var auth = await account.authorizationClient.authorizationForScopes(scopes);
    if (auth == null && interactive) {
      auth = await account.authorizationClient.authorizeScopes(scopes);
    }
    if (auth == null) {
      throw const BackupException('صلاحية الوصول إلى Google Drive غير مفعّلة.');
    }
    final client = BearerAuthClient(auth.accessToken);
    try {
      return await action(drive.DriveApi(client));
    } on BackupException {
      rethrow;
    } catch (e) {
      throw BackupException('حدث خطأ أثناء الاتصال بـ Google Drive.', cause: e);
    } finally {
      client.close();
    }
  }
}
