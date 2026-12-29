import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'order_controller.dart';

// Halaman pemesanan: pilih jumlah → buat order → unggah bukti bayar
class OrderView extends GetView<OrderController> {
  const OrderView({super.key});

  static final _rupiah =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesan Tiket')),
      body: Obx(() {
        // Tahap 2: order sudah dibuat → form unggah bukti bayar
        if (controller.order.value != null) return _buildUploadStage(context);
        return _buildCheckoutStage(context);
      }),
    );
  }

  // ─── Tahap 1: checkout ────────────────────────────────────────────────
  Widget _buildCheckoutStage(BuildContext context) {
    final event = controller.event;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('${event.eventDate} • ${event.location}'),
                const SizedBox(height: 4),
                Text('${_rupiah.format(event.price)} / tiket'),
                Text('Sisa kuota: ${event.quotaRemaining}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Jumlah Tiket', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.outlined(
              key: const Key('decrementButton'),
              onPressed: controller.decrement,
              icon: const Icon(Icons.remove),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Obx(
                () => Text(
                  '${controller.quantity.value}',
                  key: const Key('quantityText'),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            IconButton.outlined(
              key: const Key('incrementButton'),
              onPressed: controller.increment,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Obx(() => _errorText()),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Bayar', style: TextStyle(fontSize: 16)),
            Obx(
              () => Text(
                _rupiah.format(controller.totalPrice),
                key: const Key('totalPriceText'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Obx(
          () => FilledButton.icon(
            key: const Key('createOrderButton'),
            onPressed: controller.isSubmitting.value ? null : _onCreateOrder,
            icon: const Icon(Icons.shopping_cart_checkout),
            label: const Text('Buat Pesanan'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onCreateOrder() async {
    final ok = await controller.createOrder();
    if (!ok && controller.errorMessage.value != null) {
      Get.snackbar(
        'Gagal',
        controller.errorMessage.value!,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ─── Tahap 2: unggah bukti bayar ──────────────────────────────────────
  Widget _buildUploadStage(BuildContext context) {
    final order = controller.order.value!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Colors.orange.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesanan #${order.orderId}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${order.quantity} tiket • Total ${_rupiah.format(order.totalAmount)}',
                ),
                const SizedBox(height: 4),
                const Text(
                  'Silakan transfer sesuai total, lalu unggah bukti pembayaran.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Obx(() {
          final img = controller.proofImage.value;
          return GestureDetector(
            onTap: () => _pickSource(context),
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey.shade50,
              ),
              child: img == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, size: 48),
                        SizedBox(height: 8),
                        Text('Ketuk untuk pilih bukti transfer'),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(img, fit: BoxFit.cover),
                    ),
            ),
          );
        }),
        const SizedBox(height: 16),
        // Indikator progres unggahan (FR-02.3)
        Obx(() {
          final p = controller.uploadProgress.value;
          if (p == null) return const SizedBox.shrink();
          return Column(
            children: [
              LinearProgressIndicator(value: p),
              const SizedBox(height: 4),
              Text('${(p * 100).toStringAsFixed(0)}%'),
            ],
          );
        }),
        Obx(() => _errorText()),
        const SizedBox(height: 16),
        Obx(
          () => FilledButton.icon(
            key: const Key('uploadProofButton'),
            onPressed:
                controller.isSubmitting.value ||
                    controller.proofImage.value == null
                ? null
                : _onUpload,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Kirim Bukti Bayar'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  void _pickSource(BuildContext context) {
    Get.bottomSheet(
      SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                Get.back();
                controller.pickProof(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Kamera'),
              onTap: () {
                Get.back();
                controller.pickProof(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.white,
    );
  }

  Future<void> _onUpload() async {
    final ok = await controller.uploadProof();
    if (ok) {
      Get.snackbar(
        'Berhasil',
        'Pembayaran terkonfirmasi, tiket diterbitkan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
      );
      controller.goToMyTickets();
    } else if (controller.errorMessage.value != null) {
      Get.snackbar(
        'Gagal',
        controller.errorMessage.value!,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Widget _errorText() {
    final msg = controller.errorMessage.value;
    if (msg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(msg, style: const TextStyle(color: Colors.red)),
    );
  }
}
