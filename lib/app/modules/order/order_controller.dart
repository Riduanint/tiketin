import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/event_model.dart';
import '../../data/models/order_model.dart';
import '../../data/providers/api_provider.dart';
import '../../routes/app_routes.dart';

// Controller pemesanan & unggah bukti bayar (FR-02.2, FR-02.3)
class OrderController extends GetxController {
  final ApiProvider api;
  final ImagePicker picker;

  OrderController({ApiProvider? api, ImagePicker? picker, EventModel? event})
    : api = api ?? ApiProvider(),
      picker = picker ?? ImagePicker(),
      _eventOverride = event;

  final EventModel? _eventOverride;
  late final EventModel event;

  final quantity = 1.obs;
  final isSubmitting = false.obs;
  final uploadProgress = RxnDouble(); // 0.0 - 1.0 saat upload berjalan
  final order = Rxn<OrderModel>();
  final proofImage = Rxn<File>();
  final errorMessage = RxnString();

  // FR-02.2: kalkulasi total real-time
  double get totalPrice => event.price * quantity.value;
  int get maxQuantity => event.quotaRemaining < 1 ? 1 : event.quotaRemaining;

  @override
  void onInit() {
    super.onInit();
    event = _eventOverride ?? Get.arguments as EventModel;
  }

  void increment() {
    if (quantity.value < maxQuantity) quantity.value++;
  }

  void decrement() {
    if (quantity.value > 1) quantity.value--;
  }

  String? validateQuantity() {
    if (quantity.value < 1) return 'Minimal 1 tiket';
    if (quantity.value > event.quotaRemaining) {
      return 'Melebihi sisa kuota (${event.quotaRemaining})';
    }
    return null;
  }

  // Buat pesanan status pending
  Future<bool> createOrder() async {
    if (validateQuantity() != null) return false;
    isSubmitting.value = true;
    errorMessage.value = null;
    try {
      order.value = await api.createOrder(event.id, quantity.value);
      return true;
    } on DioException catch (e) {
      errorMessage.value =
          e.response?.data?['message'] ?? 'Gagal membuat pesanan';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> pickProof(ImageSource source) async {
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) proofImage.value = File(picked.path);
  }

  // Unggah bukti bayar multipart → server auto-approve → tiket terbit
  Future<bool> uploadProof() async {
    final file = proofImage.value;
    final current = order.value;
    if (file == null || current == null) return false;
    isSubmitting.value = true;
    uploadProgress.value = 0;
    errorMessage.value = null;
    try {
      await api.payOrder(
        current.orderId,
        file,
        onProgress: (p) => uploadProgress.value = p,
      );
      return true;
    } on DioException catch (e) {
      errorMessage.value =
          e.response?.data?['message'] ?? 'Gagal mengunggah bukti bayar';
      return false;
    } finally {
      isSubmitting.value = false;
      uploadProgress.value = null;
    }
  }

  void goToMyTickets() => Get.offAllNamed(AppRoutes.myTickets);
}
