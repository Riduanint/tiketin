import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/models/event_model.dart';
import '../../routes/app_routes.dart';
import '../auth/auth_controller.dart';
import 'customer_home_controller.dart';

// FR-02.1: katalog event + pencarian + pull-to-refresh
class CustomerHomeView extends GetView<CustomerHomeController> {
  const CustomerHomeView({super.key});

  static final _rupiah =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Event'),
        actions: [
          IconButton(
            key: const Key('myTicketsButton'),
            icon: const Icon(Icons.confirmation_number_outlined),
            tooltip: 'Tiket Saya',
            onPressed: () => Get.toNamed(AppRoutes.myTickets),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: auth.logout,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              key: const Key('searchField'),
              onChanged: controller.onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari event…',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.events.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value != null &&
            controller.events.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value!),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: controller.fetchEvents,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }
        if (controller.events.isEmpty) {
          return const Center(child: Text('Belum ada event tersedia'));
        }
        return RefreshIndicator(
          onRefresh: controller.fetchEvents,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: controller.events.length,
            itemBuilder: (context, i) =>
                _EventCard(event: controller.events[i], rupiah: _rupiah),
          ),
        );
      }),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final NumberFormat rupiah;

  const _EventCard({required this.event, required this.rupiah});

  @override
  Widget build(BuildContext context) {
    final soldOut = event.quotaRemaining <= 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: soldOut
            ? null
            : () => Get.toNamed(AppRoutes.order, arguments: event),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: soldOut
                          ? Colors.red.shade50
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      soldOut ? 'Habis' : 'Sisa ${event.quotaRemaining}',
                      style: TextStyle(
                        fontSize: 12,
                        color: soldOut
                            ? Colors.red.shade700
                            : Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 14),
                  const SizedBox(width: 6),
                  Text(event.eventDate, style: const TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      event.location,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${rupiah.format(event.price)} / tiket',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
