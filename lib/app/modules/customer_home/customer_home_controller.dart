import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../data/models/event_model.dart';
import '../../data/providers/api_provider.dart';

// Controller katalog event (FR-02.1)
class CustomerHomeController extends GetxController {
  final ApiProvider api;

  CustomerHomeController({ApiProvider? api}) : api = api ?? ApiProvider();

  final events = <EventModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchEvents();
    // Debounce pencarian: tunggu 500ms setelah user berhenti mengetik
    debounce(
      searchQuery,
      (_) => fetchEvents(),
      time: const Duration(milliseconds: 3000),
    );
  }

  void onSearchChanged(String value) => searchQuery.value = value;

  Future<void> fetchEvents() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      events.value = await api.getEvents(
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
      );
    } on DioException catch (e) {
      errorMessage.value =
          e.response?.data?['message'] ?? 'Gagal memuat daftar event';
    } finally {
      isLoading.value = false;
    }
  }
}
