import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/network/dio_client.dart';
import '../models/event_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

// Hasil login: token + user
class LoginResult {
  final String token;
  final UserModel user;

  LoginResult({required this.token, required this.user});
}

// Hasil validasi tiket (dipakai juga untuk kasus gagal/422)
class ValidationResult {
  final bool valid;
  final String message;
  final String? buyerName;
  final String? eventTitle;
  final String? checkedInAt;
  final String? usedAt;

  ValidationResult({
    required this.valid,
    required this.message,
    this.buyerName,
    this.eventTitle,
    this.checkedInAt,
    this.usedAt,
  });
}

// Remote provider: semua komunikasi dengan REST API (Dio dapat di-inject untuk test)
class ApiProvider {
  final Dio _dio;

  ApiProvider({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  Future<LoginResult> login(String email, String password) async {
    final res = await _dio.post(
      '/api/v1/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    return LoginResult(
      token: res.data['token'],
      user: UserModel.fromJson(res.data['user']),
    );
  }

  Future<List<EventModel>> getEvents({String? search}) async {
    final res = await _dio.get(
      '/api/v1/events',
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    final List list = res.data['data'] ?? [];
    return list.map((e) => EventModel.fromJson(e)).toList();
  }

  Future<OrderModel> createOrder(int eventId, int quantity) async {
    final res = await _dio.post(
      '/api/v1/orders',
      data: {
        'event_id': eventId,
        'quantity': quantity,
      },
    );
    return OrderModel.fromJson(res.data['data']);
  }

  // Unggah bukti bayar multipart + callback progres (0.0 - 1.0)
  Future<void> payOrder(
    int orderId,
    File proofFile, {
    void Function(double progress)? onProgress,
  }) async {
    final form = FormData.fromMap({
      'payment_proof': await MultipartFile.fromFile(
        proofFile.path,
        filename: proofFile.path.split('/').last,
      ),
    });
    await _dio.post(
      '/api/v1/orders/$orderId/pay',
      data: form,
      onSendProgress: (sent, total) {
        if (total > 0 && onProgress != null) onProgress(sent / total);
      },
    );
  }

  // Cabut token di server — token yang sama tidak bisa dipakai lagi
  Future<void> logout() async {
    await _dio.post('/api/v1/logout');
  }
}
