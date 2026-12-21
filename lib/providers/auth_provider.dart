import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/user_account.dart';
import '../services/auth_crypto.dart';
import '../services/demo_seed_service.dart';
import '../services/storage_service.dart';
import 'storage_provider.dart';

/// Structured auth error codes so screens can render localized messages.
enum AuthErrorCode {
  emailAlreadyExists,
  invalidCredentials,
  notSignedIn,
  emailInUse,
  demoEmailLocked,
  storageFailure,
}

class AuthState {
  final UserAccount? currentUser;
  final List<UserAccount> accounts;

  const AuthState({required this.currentUser, required this.accounts});

  bool get isAuthenticated => currentUser != null;

  bool get isDemoUser => currentUser?.id == DemoSeedService.demoUserId;

  AuthState copyWith({
    UserAccount? currentUser,
    bool clearCurrentUser = false,
    List<UserAccount>? accounts,
  }) {
    return AuthState(
      currentUser: clearCurrentUser ? null : (currentUser ?? this.currentUser),
      accounts: accounts ?? this.accounts,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final storage = ref.watch(storageServiceProvider);
    final rawUsers = storage.readJsonList(StorageService.keyUsers);
    final users = rawUsers.map(UserAccount.fromJson).toList();

    // Ensure the local demo student account always exists with its canonical identity.
    final demoIndex = users.indexWhere(
      (u) =>
          u.id == DemoSeedService.demoUserId ||
          u.email.toLowerCase() == DemoSeedService.demoEmail,
    );
    if (demoIndex == -1) {
      users.insert(0, DemoSeedService.createDemoUser());
      _safeWriteUsers(storage, users);
    } else if (users[demoIndex].email.toLowerCase() !=
        DemoSeedService.demoEmail) {
      // Repair demo account email if corrupted from earlier state.
      users[demoIndex] = users[demoIndex].copyWith(
        email: DemoSeedService.demoEmail,
      );
      _safeWriteUsers(storage, users);
    }

    final activeId = storage.getString(StorageService.keyActiveUserId);
    UserAccount? activeUser;
    if (activeId != null) {
      for (final u in users) {
        if (u.id == activeId) {
          activeUser = u;
          break;
        }
      }
    }

    return AuthState(currentUser: activeUser, accounts: users);
  }

  void _safeWriteUsers(StorageService storage, List<UserAccount> users) {
    storage
        .writeJsonList(
          StorageService.keyUsers,
          users.map((u) => u.toJson()).toList(),
        )
        .catchError((_) {});
  }

  /// Registers a new local demo account using a salted SHA-256 hash.
  /// Returns an [AuthErrorCode] on failure, or null on success.
  Future<AuthErrorCode?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    final exists = state.accounts.any(
      (u) => u.email.toLowerCase() == cleanEmail,
    );
    if (exists) {
      return AuthErrorCode.emailAlreadyExists;
    }

    final salt = AuthCrypto.generateSalt();
    final hash = AuthCrypto.hashPassword(password, salt);
    final account = UserAccount(
      id: IdGenerator.next('usr'),
      name: cleanName,
      email: cleanEmail,
      passwordHash: hash,
      salt: salt,
      createdAt: DateTime.now(),
    );

    final updatedAccounts = [...state.accounts, account];
    final previous = state;
    state = AuthState(currentUser: account, accounts: updatedAccounts);

    try {
      final storage = ref.read(storageServiceProvider);
      await storage.writeJsonList(
        StorageService.keyUsers,
        updatedAccounts.map((u) => u.toJson()).toList(),
      );
      await storage.setString(StorageService.keyActiveUserId, account.id);
      return null;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return AuthErrorCode.storageFailure;
    }
  }

  /// Verifies email and password against stored salted hash.
  Future<AuthErrorCode?> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    UserAccount? match;
    for (final u in state.accounts) {
      if (u.email.toLowerCase() == cleanEmail) {
        match = u;
        break;
      }
    }
    if (match == null ||
        !AuthCrypto.verifyPassword(password, match.salt, match.passwordHash)) {
      return AuthErrorCode.invalidCredentials;
    }

    final previous = state;
    state = state.copyWith(currentUser: match);
    try {
      final storage = ref.read(storageServiceProvider);
      await storage.setString(StorageService.keyActiveUserId, match.id);
      return null;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return AuthErrorCode.storageFailure;
    }
  }

  Future<AuthErrorCode?> loginWithDemoAccount() async {
    return login(
      email: DemoSeedService.demoEmail,
      password: DemoSeedService.demoPassword,
    );
  }

  /// Updates the signed-in student's profile while protecting the demo
  /// account's email identity so quick demo login never breaks.
  Future<AuthErrorCode?> updateProfile({
    required String name,
    required String email,
  }) async {
    final current = state.currentUser;
    if (current == null) return AuthErrorCode.notSignedIn;

    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (current.id == DemoSeedService.demoUserId &&
        cleanEmail != DemoSeedService.demoEmail) {
      return AuthErrorCode.demoEmailLocked;
    }

    final duplicate = state.accounts.any(
      (u) => u.id != current.id && u.email.toLowerCase() == cleanEmail,
    );
    if (duplicate) {
      return AuthErrorCode.emailInUse;
    }

    final updated = current.copyWith(name: cleanName, email: cleanEmail);
    final updatedList = state.accounts
        .map((u) => u.id == current.id ? updated : u)
        .toList();

    final previous = state;
    state = AuthState(currentUser: updated, accounts: updatedList);
    try {
      final storage = ref.read(storageServiceProvider);
      await storage.writeJsonList(
        StorageService.keyUsers,
        updatedList.map((u) => u.toJson()).toList(),
      );
      return null;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return AuthErrorCode.storageFailure;
    }
  }

  Future<void> logout() async {
    final previous = state;
    state = state.copyWith(clearCurrentUser: true);
    try {
      final storage = ref.read(storageServiceProvider);
      await storage.remove(StorageService.keyActiveUserId);
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
