import 'dart:async';

import 'package:quick_cart/core/utils/token_manager.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/auth_local_datasource.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  UserModel _toUserModel(User user) {
    if (user is UserModel) return user;
    return UserModel(
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      phone: user.phone,
      photoUrl: user.photoUrl,
      fcmToken: user.fcmToken,
      userRole: user.userRole ?? 'user',
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      addresses: user.addresses ?? const [],
      firebaseUid: user.firebaseUid,
    );
  }

  @override
  Stream<User?> get authStateChanges {
    return remoteDataSource.authStateChanges.asyncMap((user) async {
      if (user != null) {
        try {
          final backendToken = await TokenManager.syncUserWithBackend();
          if (backendToken != null && backendToken.isNotEmpty) {
            
            await localDataSource.cacheUser(_toUserModel(user));
            await localDataSource.cacheToken(backendToken);
          } else {
            
          }
          return user;
        } catch (e) {
          
          return user;
        }
      }
      return null;
    });
  }

  @override
  Future<User> signInWithEmailPassword(String email, String password) async {
    try {
      final user =
      await remoteDataSource.signInWithEmailPassword(email, password);

      final backendToken =
      await TokenManager.syncUserWithBackend(forceRefresh: true);

      if (backendToken != null && backendToken.isNotEmpty) {
        await localDataSource.cacheUser(_toUserModel(user));
        await localDataSource.cacheToken(backendToken);
      } else {
        throw const ServerFailure(message: 'Failed to authenticate with backend');
      }

      return user;
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<User> signUpWithEmailPassword(
      String email,
      String password,
      String displayName,
      ) async {
    try {
      final user = await remoteDataSource.signUpWithEmailPassword(
        email,
        password,
        displayName,
      );

      final backendToken =
      await TokenManager.syncUserWithBackend(forceRefresh: true);

      if (backendToken != null && backendToken.isNotEmpty) {
        await localDataSource.cacheUser(_toUserModel(user));
        await localDataSource.cacheToken(backendToken);
      } else {
        throw const ServerFailure(message: 'Failed to authenticate with backend');
      }

      return user;
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await remoteDataSource.resetPassword(email);
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<User> signInWithGoogle() async {
    try {
      final user = await remoteDataSource.signInWithGoogle();

      final backendToken =
      await TokenManager.syncUserWithBackend(forceRefresh: true);

      if (backendToken != null && backendToken.isNotEmpty) {
        await localDataSource.cacheUser(_toUserModel(user));
        await localDataSource.cacheToken(backendToken);
      } else {
        throw const ServerFailure(message: 'Failed to authenticate with backend');
      }

      return user;
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<User> signInWithFacebook() async {
    try {
      final user = await remoteDataSource.signInWithFacebook();

      final backendToken =
      await TokenManager.syncUserWithBackend(forceRefresh: true);

      if (backendToken != null && backendToken.isNotEmpty) {
        await localDataSource.cacheUser(_toUserModel(user));
        await localDataSource.cacheToken(backendToken);
      } else {
        throw const ServerFailure(message: 'Failed to authenticate with backend');
      }

      return user;
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(User) verificationCompleted,
    required Function(Exception) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    try {
      await remoteDataSource.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (user) async {
          final backendToken =
          await TokenManager.syncUserWithBackend(forceRefresh: true);

          if (backendToken != null && backendToken.isNotEmpty) {
            await localDataSource.cacheUser(_toUserModel(user));
            await localDataSource.cacheToken(backendToken);
          }

          verificationCompleted(user);
        },
        verificationFailed: (e) => verificationFailed(e),
        codeSent: codeSent,
        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
      );
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<User> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    try {
      final user = await remoteDataSource.verifyOTP(
        verificationId: verificationId,
        otp: otp,
      );

      final backendToken =
      await TokenManager.syncUserWithBackend(forceRefresh: true);

      if (backendToken != null && backendToken.isNotEmpty) {
        await localDataSource.cacheUser(_toUserModel(user));
        await localDataSource.cacheToken(backendToken);
      } else {
        throw const ServerFailure(message: 'Failed to authenticate with backend');
      }

      return user;
    } on AuthException catch (e) {
      throw AuthFailure(message: e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      

      // Step 1: Clear local data SYNCHRONOUSLY (must complete)
      
      await localDataSource.clearCache();
      

      
      await TokenManager.clearToken();
      

      // Step 2: Sign out from Firebase (can happen in background)
      
      unawaited(remoteDataSource.signOut().then((_) {
        
      }).catchError((error) {
        
      }));

      
    } catch (e) {
      
      // Even if there's an error, try to clear local data
      try {
        await localDataSource.clearCache();
        await TokenManager.clearToken();
      } catch (_) {}
      rethrow;
    }
  }
}