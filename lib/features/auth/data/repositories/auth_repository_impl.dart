import 'package:dalleni/core/network/api_exception.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/jwt_utils.dart';
import '../../../../core/services/token_scheduler.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/confirm_reset_code_request_model.dart';
import '../models/forgot_password_request_model.dart';
import '../models/login_request_model.dart';
import '../models/refresh_token_request_model.dart';
import '../models/reset_password_request_model.dart';
import '../models/sign_up_request_model.dart';
import '../models/verfiy_identitiy_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required LocalStorageService localStorageService,
    required TokenScheduler tokenScheduler,
  }) : _remoteDataSource = remoteDataSource,
       _localStorageService = localStorageService,
       _tokenScheduler = tokenScheduler;

  final AuthRemoteDataSource _remoteDataSource;
  final LocalStorageService _localStorageService;
  final TokenScheduler _tokenScheduler;

  // ─── Login ────────────────────────────────────────────────────────────────

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final session = await _remoteDataSource.login(
      LoginRequestModel(userNameOrEmail: email, password: password),
    );

    await _persistSession(session);

    return session;
  }

  // ─── Verify OTP ───────────────────────────────────────────────────────────

  @override
  Future<bool> verifyOtp({required String email, required String code}) async {
    final session = await _remoteDataSource.verifyOtp(
      VerfiyOTPRequestModel(email: email, code: code),
    );

    return session;
  }

  @override
  Future<void> resendConfirmationEmail({required String email}) =>
      _remoteDataSource.resendConfirmationEmail(email);

  // ─── Refresh Token ────────────────────────────────────────────────────────

  @override
  Future<AuthSession> RefreshToken({
    required String accessToken,
    required String refreshToken,
  }) async {
    // NOTE: refreshToken is opaque (not a JWT). Never call
    // JwtUtils.extractExpiry(refreshToken) — it will throw and abort this
    // method before the actual refresh API call ever runs.

    final session = await _remoteDataSource.refreshToken(
      RefreshTokenRequestModel(token: accessToken, refreshToken: refreshToken),
    );

    // NOTE: same reasoning — do not decode session.refreshToken as a JWT.

    await _persistSession(session);

    return session;
  }

  // ─── Sign Up ──────────────────────────────────────────────────────────────

  @override
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String userName,
    required String email,
    required String password,
    required String phoneNumber,
    String? profileImagePath,
  }) {
    return _remoteDataSource.signUp(
      SignUpRequestModel(
        firstName: firstName,
        lastName: lastName,
        userName: userName,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
        profileImagePath: profileImagePath,
      ),
    );
  }

  // ─── Restore Session ──────────────────────────────────────────────────────
  @override
  Future<void> restoreSession() async {
    final accessToken = _localStorageService.getToken();
    final refreshToken = _localStorageService.getRefreshToken();
    final accessExpiresAt = _localStorageService.getAccessTokenExpiresAt();
    final refreshExpiresAt = _localStorageService.getrefreashTokenExpiresAt();

    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      return;
    }

    final now = DateTime.now().toUtc();

    // Logout only when we KNOW the refresh token expired.
    // A missing/null refreshTokenExpiresAt must NEVER trigger a logout.
    if (refreshExpiresAt != null && !refreshExpiresAt.isAfter(now)) {
      await logout();
      return;
    }

    if (accessExpiresAt == null) {
      return;
    }

    // Access token already expired.
    if (!accessExpiresAt.isAfter(now)) {
      try {
        await RefreshToken(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      } on ApiException catch (e) {
        // Stay signed in when the server is merely unreachable.
        if (e.statusCode != null && e.statusCode! < 500) await logout();
      } catch (e) {
        debugPrint('Token refresh failed: $e');
      }
      return;
    }

    // Access token is still valid.
    _scheduleTokenRefresh(accessExpiresAt);
  }

  // ─── Logout ───────────────────────────────────────────────────────────────

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout(
        accessToken: _localStorageService.getToken(),
      );
    } catch (_) {
      // Ignore logout API errors.
      // Local cleanup must always happen.
    }

    _tokenScheduler.cancel();

    await _localStorageService.clearSession();
  }

  // ─── Forgot Password ─────────────────────────────────────────────────────

  @override
  Future<bool> sendResetCode({required String email}) =>
      _remoteDataSource.sendResetCode(ForgotPasswordRequestModel(email: email));

  @override
  Future<bool> confirmResetCode({
    required String email,
    required String code,
  }) => _remoteDataSource.confirmResetCode(
    ConfirmResetCodeRequestModel(email: email, code: code),
  );

  @override
  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) => _remoteDataSource.resetPassword(
    ResetPasswordRequestModel(email: email, code: '', newPassword: newPassword),
  );

  @override
  Future<bool> resendResetCode({required String email}) => _remoteDataSource
      .resendResetCode(ForgotPasswordRequestModel(email: email));

  // ─── Persist Session ─────────────────────────────────────────────────────
  Future<void> _persistSession(AuthSession session) async {
    final accessExpiry = session.accessTokenExpiresAt;
    final refreshExpiry = session.refreshTokenExpiresAt;

    final now = DateTime.now();
    final nowUtc = now.toUtc();

    // Save tokens + expirations exactly once, in one place.
    await _localStorageService.saveToken(session.accessToken);
    await _localStorageService.saveRefreshToken(session.refreshToken);
    await _localStorageService.saveAccessTokenExpiresAt(
      session.accessTokenExpiresAt,
    );
    await _localStorageService.saveRefereshTokenExpiresAt(
      session.refreshTokenExpiresAt,
    );

    final userId = JwtUtils.extractUserId(session.accessToken);
    if (userId != null && userId.isNotEmpty) {
      await _localStorageService.saveUserId(userId);
    }

    // Schedule using the NEW access token expiry — never a JWT decode.
    _scheduleTokenRefresh(session.accessTokenExpiresAt);
  }

  // ─── Token Scheduler ──────────────────────────────────────────────────────

  void _scheduleTokenRefresh(DateTime accessTokenExpiresAt) {
    _tokenScheduler.schedule(
      accessTokenExpiresAt: accessTokenExpiresAt,
      onRefreshDue: () async {
        final latestAccessToken = _localStorageService.getToken();

        final latestRefreshToken = _localStorageService.getRefreshToken();

        if (latestAccessToken == null ||
            latestAccessToken.isEmpty ||
            latestRefreshToken == null ||
            latestRefreshToken.isEmpty) {
          await logout();
          return;
        }

        try {
          await RefreshToken(
            accessToken: latestAccessToken,
            refreshToken: latestRefreshToken,
          );
        } on ApiException catch (e) {
          // Stay signed in when the server is merely unreachable.
          if (e.statusCode != null && e.statusCode! < 500) await logout();
        } catch (e) {
          debugPrint('Token refresh failed: $e');
        }
      },
    );
  }
}
