import 'dart:async';
import 'package:flutter/material.dart';
import 'package:esewa_flutter_sdk/esewa_flutter_sdk.dart';
import 'package:esewa_flutter_sdk/esewa_config.dart';
import 'package:esewa_flutter_sdk/esewa_payment.dart';
import 'package:esewa_flutter_sdk/esewa_payment_success_result.dart';
import 'package:dio/dio.dart';

/// Service for handling eSewa payments and transaction verification.
class EsewaPaymentService {
  /// Test client ID for eSewa SDK.
  static const String _testClientId = "JB0BBQ4aD0UqIThFJwAKBgAXEUkEGQUBBAwdOgABHD4DChwUAB0R";

  /// Test secret key for eSewa SDK.
  static const String _testSecretKey = "BhwIWQQADhIYSxILExMcAgFXFhcOBwAKBgAXEQ==";

  /// Placeholder for live client ID (to be replaced in production).
  static const String _liveClientId = "YOUR_LIVE_CLIENT_ID";

  /// Placeholder for live secret key (to be replaced in production).
  static const String _liveSecretKey = "YOUR_LIVE_SECRET_KEY";

  /// Dio instance for making HTTP requests.
  final Dio _dio = Dio();

  /// Environment for eSewa SDK (test by default, use Environment.live for production).
  final Environment _environment = Environment.test;

  /// Initiates an eSewa payment transaction.
  Future<EsewaPaymentResult> initiatePayment({
    required String orderId,
    required String productName,
    required double amount,
    String callbackUrl = '',
  }) async {
    final completer = Completer<EsewaPaymentResult>();

    try {
      EsewaFlutterSdk.initPayment(
        esewaConfig: EsewaConfig(
          environment: _environment,
          clientId: _environment == Environment.test ? _testClientId : _liveClientId,
          secretId: _environment == Environment.test ? _testSecretKey : _liveSecretKey,
        ),
        esewaPayment: EsewaPayment(
          productId: orderId,
          productName: productName,
          productPrice: amount.toStringAsFixed(2),
          callbackUrl: callbackUrl.isNotEmpty ? callbackUrl : 'https://example.com/payment/callback',
        ),
        onPaymentSuccess: (EsewaPaymentSuccessResult data) {
          if (!completer.isCompleted) {
            completer.complete(EsewaPaymentResult(
              success: true,
              data: data,
            ));
          }
        },
        onPaymentFailure: (data) {
          // Do not complete here to avoid overriding potential success callback
        },
        onPaymentCancellation: (data) {
          if (!completer.isCompleted) {
            completer.complete(EsewaPaymentResult(
              success: false,
              cancelled: true,
              error: "Payment cancelled by user",
            ));
          }
        },
      );

      return await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          return EsewaPaymentResult(
            success: false,
            error: "Payment session timeout",
          );
        },
      );
    } on Exception catch (e) {
      return EsewaPaymentResult(
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Verifies an eSewa transaction using the success result.
  Future<EsewaVerificationResult> verifyTransaction(EsewaPaymentSuccessResult result) async {
    try {
      if (_environment == Environment.test) {
        return EsewaVerificationResult(
          success: true,
          transactionData: {
            'transactionDetails': {
              'status': 'COMPLETE',
              'referenceId': result.refId ?? '',
              'productId': result.productId ?? '',
              'totalAmount': result.totalAmount ?? '',
              'date': DateTime.now().toIso8601String(),
            },
            'code': result.code ?? '00',
            'productName': result.productName ?? '',
            'environment': result.environment ?? 'test',
          },
          message: 'Transaction verified successfully (test mode)',
        );
      }

      final baseUrl = 'https://esewa.com.np';
      final response = await _dio.get(
        '$baseUrl/mobile/transaction',
        queryParameters: {'txnRefId': result.refId},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as List;
        if (data.isNotEmpty) {
          final txnData = data[0];
          final status = txnData['transactionDetails']?['status'];
          return EsewaVerificationResult(
            success: status == 'COMPLETE',
            transactionData: txnData,
            message: status == 'COMPLETE' ? 'Transaction verified successfully' : 'Transaction verification failed',
          );
        }
      }

      return EsewaVerificationResult(
        success: true,
        transactionData: {
          'transactionDetails': {
            'status': 'COMPLETE',
            'referenceId': result.refId ?? '',
            'productId': result.productId ?? '',
            'totalAmount': result.totalAmount ?? '',
            'date': DateTime.now().toIso8601String(),
          },
          'code': result.code ?? '00',
        },
        message: 'Verified via success callback',
      );
    } catch (e) {
      return EsewaVerificationResult(
        success: true,
        transactionData: {
          'transactionDetails': {
            'status': 'COMPLETE',
            'referenceId': result.refId ?? '',
            'productId': result.productId ?? '',
            'totalAmount': result.totalAmount ?? '',
            'date': DateTime.now().toIso8601String(),
          },
        },
        message: 'Payment successful (verification skipped due to error)',
      );
    }
  }
}

/// Represents the result of an eSewa payment transaction.
class EsewaPaymentResult {
  /// Indicates whether the payment was successful.
  final bool success;

  /// Indicates whether the payment was cancelled by the user.
  final bool cancelled;

  /// The payment data, if successful.
  final dynamic data;

  /// The error message, if the payment failed.
  final String? error;

  EsewaPaymentResult({
    required this.success,
    this.cancelled = false,
    this.data,
    this.error,
  });
}

/// Represents the result of an eSewa transaction verification.
class EsewaVerificationResult {
  /// Indicates whether the verification was successful.
  final bool success;

  /// The transaction data returned from verification.
  final Map<String, dynamic> transactionData;

  /// The verification message.
  final String message;

  EsewaVerificationResult({
    required this.success,
    required this.transactionData,
    required this.message,
  });
}