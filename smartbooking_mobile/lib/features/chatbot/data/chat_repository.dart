import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/api_exception.dart';
import '../models/chat_models.dart';

class ChatRepository {
  ChatRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ChatSession?> getLatestActiveSession() async {
    const queryParameters = {
      'isActive': true,
      'page': 1,
      'pageSize': 1,
    };

    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/api/chat/sessions',
        queryParameters: queryParameters,
      );

      _logChatResponse(
        method: 'GET',
        path: '/api/chat/sessions',
        queryParameters: queryParameters,
        statusCode: response.statusCode,
        data: response.data,
      );

      final sessions = parseChatSessions(response.data);
      return sessions.isEmpty ? null : sessions.first;
    } on DioException catch (error) {
      _logChatError(
        method: 'GET',
        path: '/api/chat/sessions',
        queryParameters: queryParameters,
        error: error,
      );
      throw _mapDioError(error, fallback: 'Failed to load chat session.');
    }
  }

  Future<ChatSession> createSession() async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/api/chat/sessions',
        data: const <String, dynamic>{},
      );

      _logChatResponse(
        method: 'POST',
        path: '/api/chat/sessions',
        statusCode: response.statusCode,
        data: response.data,
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      return ChatSession.fromJson(data);
    } on DioException catch (error) {
      _logChatError(method: 'POST', path: '/api/chat/sessions', error: error);
      throw _mapDioError(error, fallback: 'Failed to create chat session.');
    }
  }

  Future<List<ChatMessage>> getMessages(
    String sessionId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    final path = '/api/chat/sessions/$sessionId/messages';
    final queryParameters = {'page': page, 'pageSize': pageSize};

    try {
      final response = await _apiClient.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );

      _logChatResponse(
        method: 'GET',
        path: path,
        queryParameters: queryParameters,
        statusCode: response.statusCode,
        data: response.data,
      );

      return parseChatMessages(response.data);
    } on DioException catch (error) {
      if (error.response?.data is Map || error.response?.data is List) {
        _logChatResponse(
          method: 'GET',
          path: path,
          statusCode: error.response?.statusCode,
          data: error.response?.data,
        );
      }

      _logChatError(method: 'GET', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to load messages.');
    }
  }

  Future<SendMessageResult> sendMessage(String sessionId, String content) async {
    final path = '/api/chat/sessions/$sessionId/messages';

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        path,
        data: {'content': content.trim()},
      );

      _logChatResponse(
        method: 'POST',
        path: path,
        statusCode: response.statusCode,
        data: response.data,
      );

      final parsed = parseSendMessageResponse(response.data);
      if (parsed == null) {
        throw ApiException('Unexpected response from chat service.');
      }

      return parsed;
    } on DioException catch (error) {
      _logChatError(method: 'POST', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to send message.');
    }
  }

  Future<ChatSession> closeSession(String sessionId) async {
    final path = '/api/chat/sessions/$sessionId/close';

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(path);

      _logChatResponse(
        method: 'POST',
        path: path,
        statusCode: response.statusCode,
        data: response.data,
      );

      final data = response.data;
      if (data == null) {
        throw ApiException('Empty response from server.');
      }

      return ChatSession.fromJson(data);
    } on DioException catch (error) {
      _logChatError(method: 'POST', path: path, error: error);
      throw _mapDioError(error, fallback: 'Failed to close chat session.');
    }
  }

  void _logChatResponse({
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

    debugPrint('[ChatAPI] $method $uri');
    debugPrint('[ChatAPI] status=$statusCode shape=${describeChatResponseShape(data)}');
  }

  void _logChatError({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    required DioException error,
  }) {
    if (!kDebugMode) {
      return;
    }

    debugPrint('[ChatAPI] ERROR $method ${error.requestOptions.uri}');
    debugPrint('[ChatAPI] status=${error.response?.statusCode} type=${error.type}');
    debugPrint('[ChatAPI] response shape=${describeChatResponseShape(error.response?.data)}');
    debugPrint('[ChatAPI] parsed=${_mapDioError(error, fallback: 'Chat request failed.').message}');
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
