import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/services/fcm_service.dart';
import '../../models/user_model.dart';
import '../local/auth_local_datasource.dart';
import 'auth_remote_datasource.dart';
import '../../../../../../generated/protos/user.pb.dart' as user_pb;

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  @override
  final firebase_auth.FirebaseAuth firebaseAuth;
  final FacebookAuth facebookAuth;
  final Dio dio;
  final AuthLocalDataSource localDataSource;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.facebookAuth,
    required this.dio,
    required this.localDataSource,
  });

  // ============================================
  // AUTH STATE STREAM
  // ============================================

  @override
  Stream<UserModel?> get authStateChanges {
    return firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user != null) {
        try {
          final userModel = UserModel.fromFirebaseUser(user);
          final fcmToken = await localDataSource.getFcmToken();
          return await syncUserWithDatabase(userModel, fcmToken: fcmToken);
        } catch (e) {
          
          return UserModel.fromFirebaseUser(user);
        }
      }
      return null;
    });
  }

  // ============================================
  // SYNC USER WITH DATABASE - PROTOBUF ONLY
  // ============================================

  @override
  Future<UserModel> syncUserWithDatabase(
      UserModel user, {
        String? fcmToken,
      }) async {
    try {
      // 1. Validate Firebase UID
      final firebaseUid = user.firebaseUid ?? user.id;
      if (firebaseUid.isEmpty) {
        
        throw const AuthException(message: 'Firebase UID is required');
      }

      // 2. Get FCM Token (from parameter, cache, or FCMService)
      String? tokenToSend = fcmToken;

      if (tokenToSend == null || tokenToSend.isEmpty) {
        // Try to get from local cache first
        tokenToSend = await localDataSource.getFcmToken();

        if (tokenToSend == null || tokenToSend.isEmpty) {
          // Try to get from FCM Service
          try {
            tokenToSend = await FCMService.instance.getToken();
            

            // Cache it for future use
            if (tokenToSend != null && tokenToSend.isNotEmpty) {
              await localDataSource.cacheFcmToken(tokenToSend);
            }
          } catch (e) {
            
          }
        } else {
          
        }
      } else {
        
      }

      // 3. Extract phone number from Firebase user
      String? phoneNumber = user.phone;

      // If phone is not in UserModel, try to get it from Firebase Auth directly
      if ((phoneNumber == null || phoneNumber.isEmpty) &&
          firebaseAuth.currentUser != null) {
        phoneNumber = firebaseAuth.currentUser!.phoneNumber;
      }

      // 4. Log sync attempt
      
      
      
      
      
      
      

      // 5. Validate that we have at least email OR phone
      if ((user.email == null || user.email!.isEmpty) &&
          (phoneNumber == null || phoneNumber.isEmpty)) {
        
        throw const AuthException(
          message: 'Either email or phone number is required for sync',
        );
      }

      // 6. Create Protocol Buffer request
      final request = user_pb.SyncFirebaseUserRequest();
      request.firebaseUid = firebaseUid;
      request.email = user.email ?? '';
      request.fullName = user.fullName ?? '';
      request.phone = phoneNumber ?? '';
      request.photoUrl = user.photoUrl ?? '';
      request.fcmToken = tokenToSend ?? '';

      final requestData = request.writeToBuffer();
      

      // 7. Send request to backend
      final response = await dio.post(
        '${ApiConstants.baseUrl}/api/users/sync-firebase',
        data: requestData,
        options: Options(
          headers: {
            'Content-Type': 'application/x-protobuf',
            'Accept': 'application/x-protobuf',
          },
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
          validateStatus: (status) {
            return status != null && status >= 200 && status < 300;
          },
        ),
      );

      // 8. Handle successful response
      if (response.statusCode == 200 || response.statusCode == 201) {
        

        // 9. Parse Protocol Buffer response
        final syncResponse = user_pb.SyncFirebaseUserResponse.fromBuffer(
          response.data as Uint8List,
        );

        
        
        
        
        
        

        // 10. Validate response
        if (!syncResponse.success) {
          throw ServerException(
            message: syncResponse.message.isNotEmpty
                ? syncResponse.message
                : 'Sync failed without error message',
          );
        }

        if (!syncResponse.hasUser()) {
          throw const ServerException(
            message: 'Sync response missing user data',
          );
        }

        // 11. Convert protobuf user to UserModel
        final syncedUser = UserModel.fromProto(syncResponse.user);

        
        
        
        
        
        

        // 12. Get token from protobuf (REQUIRED)
        if (syncResponse.token.isEmpty) {
          
          throw const ServerException(
            message: 'Authentication token not received from server',
          );
        }

        final backendToken = syncResponse.token;
        

        // 13. Cache the backend token
        await localDataSource.cacheToken(backendToken);
        

        // 14. Cache the user data
        await localDataSource.cacheUser(syncedUser);
        

        // 15. Cache the FCM token if it was sent
        if (tokenToSend != null && tokenToSend.isNotEmpty) {
          await localDataSource.cacheFcmToken(tokenToSend);
          
        }

        return syncedUser;
      } else {
        // 16. Handle error responses
        throw ServerException(
          message: 'Server returned error ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      

      // Handle specific error codes
      if (e.response != null) {
        
        

        // Try to extract error message from response
        String errorMessage = 'Network error during sync';

        if (e.response!.data != null) {
          if (e.response!.data is Map) {
            errorMessage = e.response!.data['message'] ?? errorMessage;
          } else if (e.response!.data is String) {
            errorMessage = e.response!.data;
          }
        }

        throw ServerException(message: errorMessage);
      }

      throw ServerException(
        message: e.message ?? 'Network error during sync',
      );
    } on ServerException {
      rethrow;
    } on AuthException {
      rethrow;
    } catch (e) {
      
      throw ServerException(
        message: 'Unexpected error during sync: ${e.toString()}',
      );
    }
  }

  // ============================================
  // EMAIL & PASSWORD AUTHENTICATION
  // ============================================

  @override
  Future<UserModel> signInWithEmailPassword(
      String email,
      String password,
      ) async {
    try {
      final userCredential = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final userModel = UserModel.fromFirebaseUser(userCredential.user!);
        final fcmToken = await localDataSource.getFcmToken();
        return await syncUserWithDatabase(userModel, fcmToken: fcmToken);
      } else {
        throw const AuthException(message: 'User is null after authentication');
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(
        message: e.message ?? 'Unknown Firebase Authentication error',
      );
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> signUpWithEmailPassword(
      String email,
      String password,
      String displayName,
      ) async {
    try {
      final userCredential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(displayName);
        await userCredential.user!.reload();
        final updatedUser = firebaseAuth.currentUser;

        if (updatedUser != null) {
          final userModel = UserModel.fromFirebaseUser(updatedUser);
          final fcmToken = await localDataSource.getFcmToken();
          return await syncUserWithDatabase(userModel, fcmToken: fcmToken);
        } else {
          throw const AuthException(message: 'User is null after reloading');
        }
      } else {
        throw const AuthException(message: 'User is null after registration');
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(
        message: e.message ?? 'Unknown Firebase Authentication error',
      );
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(
        message: e.message ?? 'Unknown Firebase Authentication error',
      );
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  // ============================================
  // GOOGLE SIGN IN
  // ============================================

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      if (GoogleSignIn.instance.supportsAuthenticate()) {
        final googleUser = await GoogleSignIn.instance.authenticate();
        final googleAuth = await googleUser.authentication;
        final credential = firebase_auth.GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );
        final userCredential = await firebaseAuth.signInWithCredential(credential);

        if (userCredential.user != null) {
          final userModel = UserModel.fromFirebaseUser(userCredential.user!);
          final fcmToken = await localDataSource.getFcmToken();
          return await syncUserWithDatabase(userModel, fcmToken: fcmToken);
        } else {
          throw const AuthException(
            message: 'User is null after Google authentication',
          );
        }
      } else {
        final googleProvider = firebase_auth.GoogleAuthProvider();
        final userCredential = await firebaseAuth.signInWithProvider(googleProvider);

        if (userCredential.user != null) {
          final userModel = UserModel.fromFirebaseUser(userCredential.user!);
          final fcmToken = await localDataSource.getFcmToken();
          return await syncUserWithDatabase(userModel, fcmToken: fcmToken);
        } else {
          throw const AuthException(
            message: 'User is null after Google authentication',
          );
        }
      }
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException(message: 'Google sign in cancelled by user');
      }
      throw AuthException(
        message: 'Google sign in failed: ${e.description ?? e.code.toString()}',
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Firebase auth error');
    } catch (e) {
      throw AuthException(message: 'Google sign in error: ${e.toString()}');
    }
  }

  // ============================================
  // FACEBOOK SIGN IN
  // ============================================

  @override
  Future<UserModel> signInWithFacebook() async {
    try {
      final LoginResult result = await facebookAuth.login(
        permissions: ['public_profile', 'email'],
        loginBehavior: LoginBehavior.dialogOnly,
      );

      if (result.status != LoginStatus.success) {
        throw AuthException(
          message: 'Facebook login failed: ${result.message}',
        );
      }

      final AccessToken? accessToken = result.accessToken;
      if (accessToken == null) {
        throw const AuthException(
          message: 'Failed to get Facebook access token',
        );
      }

      final userData = await facebookAuth.getUserData(
        fields: "name,email,picture.width(200)",
      );

      final firebase_auth.OAuthCredential credential =
      firebase_auth.FacebookAuthProvider.credential(accessToken.tokenString);

      final userCredential = await firebaseAuth.signInWithCredential(credential);

      if (userCredential.user != null) {
        if ((userCredential.user!.displayName == null ||
            userCredential.user!.displayName!.isEmpty ||
            userCredential.user!.displayName == "-") &&
            userData['name'] != null) {
          await userCredential.user!.updateDisplayName(
            userData['name'].toString(),
          );
        }

        if (userCredential.user!.photoURL == null &&
            userData['picture'] != null &&
            userData['picture']['data'] != null &&
            userData['picture']['data']['url'] != null) {
          final photoUrl = userData['picture']['data']['url'].toString();
          await userCredential.user!.updatePhotoURL(photoUrl);
        }

        await userCredential.user!.reload();
        final updatedUser = firebaseAuth.currentUser!;

        final userModel = UserModel.fromFirebaseUser(updatedUser);
        final fcmToken = await localDataSource.getFcmToken();
        return await syncUserWithDatabase(userModel, fcmToken: fcmToken);
      } else {
        throw const AuthException(
          message: 'User is null after Facebook authentication',
        );
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(
        message: e.message ?? 'Unknown Firebase Authentication error',
      );
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  // ============================================
  // PHONE AUTHENTICATION
  // ============================================

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(UserModel) verificationCompleted,
    required Function(Exception) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    try {
      

      await firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted:
            (firebase_auth.PhoneAuthCredential credential) async {
          
          try {
            final userCredential = await firebaseAuth.signInWithCredential(
              credential,
            );
            if (userCredential.user != null) {
              final userModel = UserModel.fromFirebaseUser(
                userCredential.user!,
              );
              final fcmToken = await localDataSource.getFcmToken();
              final syncedUser = await syncUserWithDatabase(
                userModel,
                fcmToken: fcmToken,
              );
              verificationCompleted(syncedUser);
            }
          } catch (e) {
            
            verificationFailed(AuthException(message: e.toString()));
          }
        },
        verificationFailed: (firebase_auth.FirebaseAuthException e) {
          
          verificationFailed(
            AuthException(message: e.message ?? 'Phone verification failed'),
          );
        },
        codeSent: (String verId, int? resendToken) {
          
          codeSent(verId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verId) {
          
          codeAutoRetrievalTimeout(verId);
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> verifyOTP({
    required String verificationId,
    required String otp,
  }) async {
    try {
      
      
      

      final credential = firebase_auth.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      final userCredential = await firebaseAuth.signInWithCredential(credential);

      if (userCredential.user != null) {
        
        
        

        final userModel = UserModel.fromFirebaseUser(userCredential.user!);
        final fcmToken = await localDataSource.getFcmToken();

        
        final syncedUser = await syncUserWithDatabase(userModel, fcmToken: fcmToken);

        
        return syncedUser;
      } else {
        throw const AuthException(
          message: 'User is null after phone authentication',
        );
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      
      throw AuthException(
        message: e.message ?? 'Invalid OTP code',
      );
    } catch (e) {
      
      throw AuthException(message: e.toString());
    }
  }

  // ============================================
  // FCM TOKEN MANAGEMENT
  // ============================================

  @override
  Future<bool> updateFcmToken(String fcmToken) async {
    try {
      

      final response = await dio.patch(
        '${ApiConstants.baseUrl}/api/users/fcm-token',
        data: {'fcm_token': fcmToken},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        

        // Cache the token locally
        await localDataSource.cacheFcmToken(fcmToken);

        return true;
      } else {
        throw ServerException(message: 'Failed to update FCM token');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data['message'] ?? 'Failed to update FCM token',
      );
    }
  }

  @override
  Future<bool> removeFcmToken() async {
    try {
      

      final response = await dio.delete(
        '${ApiConstants.baseUrl}/api/users/fcm-token',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        

        // Clear local cache
        await localDataSource.clearFcmToken();

        return true;
      } else {
        throw ServerException(message: 'Failed to remove FCM token');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data['message'] ?? 'Failed to remove FCM token',
      );
    }
  }

  // ============================================
  // SIGN OUT
  // ============================================

  @override
  Future<void> signOut() async {
    try {
      

      // Remove FCM token from server first
      try {
        await removeFcmToken();
      } catch (e) {
        
        // Continue with signout even if this fails
      }

      // Sign out from Firebase
      await firebaseAuth.signOut();
      

      // Sign out from Google
      try {
        
        await GoogleSignIn.instance.disconnect().timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            
            return;
          },
        );
        
      } catch (e) {
        
      }

      // Sign out from Facebook
      try {
        
        await facebookAuth.logOut();
        
      } catch (e) {
        
      }

      
    } catch (e) {
      
      throw AuthException(message: e.toString());
    }
  }
}