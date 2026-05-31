import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/api_exception.dart';
import '../models/payment_models.dart';

class PaymentsRepository {
  PaymentsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<PaymentItem>> getPayments() async {
    const queryParameters = {
      'page': 1,
      'pageSize': 100,
    };

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/payments',
        queryParameters: queryParameters,
      );

      _logPaymentsResponse(
        method: 'GET',
        path: '/api/payments',
        queryParameters: queryParameters,
        statusCode: response.statusCode,
        data: response.data,
      );

      return parsePaymentItems(response.data);
    } on DioException catch (error) {
      _logPaymentsError(
        method: 'GET',
        path: '/api/payments',
        queryParameters: queryParameters,
        error: error,
      );
      throw _mapDioError(error, fallback: 'Failed to load payments.');
    } catch (error, stackTrace) {
      debugPrint('[PaymentsAPI] Unexpected error: $error');
      debugPrint('[PaymentsAPI] $stackTrace');
      throw ApiException('Failed to load payments.');
    }
  }

  Future<PaymentItem> getById(String id) async {
    final path = '/api/payments/$id';

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);

      _logPaymentsResponse(
        method: 'GET',
        path: path,
        statusCode: response.statusCode,
        data: response.data,
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Payment not found.');
      }

      return PaymentItem.fromJson(data);
    } on DioException catch (error) {
      _logPaymentsError(method: 'GET', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to load payment details.');
    }
  }

  Future<PaymentItem?> getByAppointmentId(String appointmentId) async {
    final path = '/api/appointments/$appointmentId/payment';

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);

      _logPaymentsResponse(
        method: 'GET',
        path: path,
        statusCode: response.statusCode,
        data: response.data,
      );

      final data = response.data;
      if (data == null) {
        return null;
      }

      return PaymentItem.fromJson(data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return null;
      }

      _logPaymentsError(method: 'GET', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to load appointment payment.');
    }
  }

  Future<PaymentItem> createPayment(String appointmentId) async {
    final path = '/api/appointments/$appointmentId/payment/create';

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        path,
        data: {'paymentMethodId': PaymentMethodIds.stripe},
      );

      _logPaymentsResponse(
        method: 'POST',
        path: path,
        statusCode: response.statusCode,
        data: response.data,
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      return PaymentItem.fromJson(data);
    } on DioException catch (error) {
      _logPaymentsError(method: 'POST', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to create payment.');
    }
  }

  Future<StripePaymentIntentResult> createStripePaymentIntent(String appointmentId) async {
    final path = '/api/appointments/$appointmentId/payment/stripe/create-intent';

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(path);

      _logPaymentsResponse(
        method: 'POST',
        path: path,
        statusCode: response.statusCode,
        data: response.data,
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      final result = StripePaymentIntentResult.fromJson(data);

      if (kDebugMode) {
        debugPrint(
          '[PaymentsAPI] Stripe intent paymentId=${result.paymentId} '
          'paymentIntentId=${result.paymentIntentId ?? 'n/a'} '
          'clientSecret=${result.clientSecret}',
        );
      }

      return result;
    } on DioException catch (error) {
      _logPaymentsError(method: 'POST', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to create Stripe payment intent.');
    }
  }

  Future<PaymentItem> verifyStripePayment(String paymentId) async {
    final path = '/api/payments/$paymentId/stripe/verify';

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(path);

      _logPaymentsResponse(
        method: 'POST',
        path: path,
        statusCode: response.statusCode,
        data: response.data,
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      return PaymentItem.fromJson(data);
    } on DioException catch (error) {
      _logPaymentsError(method: 'POST', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to verify Stripe payment.');
    }
  }

  void _logPaymentsResponse({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    required int? statusCode,
    required Object? data,
  }) {
    if (!kDebugMode) {
      return;
    }

    final uri = Uri.parse(ApiConfig.baseUrl).replace(
      path: path,
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    debugPrint('[PaymentsAPI] $method $uri');
    debugPrint('[PaymentsAPI] status=$statusCode shape=${describePaymentsResponseShape(data)}');
  }

  void _logPaymentsError({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    required DioException error,
  }) {
    if (!kDebugMode) {
      return;
    }

    debugPrint('[PaymentsAPI] ERROR $method ${error.requestOptions.uri}');
    debugPrint('[PaymentsAPI] status=${error.response?.statusCode} type=${error.type}');
    debugPrint('[PaymentsAPI] response shape=${describePaymentsResponseShape(error.response?.data)}');
    debugPrint('[PaymentsAPI] parsed=${_mapDioError(error, fallback: 'Payments request failed.').message}');
  }

  ApiException _mapDioError(DioException error, {required String fallback}) {
    final response = error.response;
    final data = response?.data;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final detail = map['detail']?.toString() ?? map['Detail']?.toString();
      if (detail != null && detail.isNotEmpty) {
        return ApiException(detail, statusCode: response?.statusCode);
      }
      final title = map['title']?.toString() ?? map['Title']?.toString();
      if (title != null && title.isNotEmpty) {
        return ApiException(title, statusCode: response?.statusCode);
      }
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        'Unable to reach the API. Check that SmartBooking is running.',
        statusCode: response?.statusCode,
      );
    }

    return ApiException(fallback, statusCode: response?.statusCode);
  }
}
