library;

// Fixture respons Soundtix untuk order aktif + pay mock + kuitansi + batal (tiket 10).

Map<String, Object?> activeOrderJson({
  String orderCode = 'ORD-20261128-A1B2C3D4',
  String eventId = '1',
  String? eventName = 'Soundtix Fest 2026: The Grand Stage',
  int totalAmount = 1500000,
  int diskonAmount = 150000,
  int platformFee = 67500,
  int finalAmount = 1417500,
  String status = 'pending',
  String? paymentExpiresAt = '2026-11-28T10:15:00.000Z',
  String? paymentUrl,
  List<Map<String, Object?>>? items,
}) => {
  'order_code': orderCode,
  'event_id': eventId,
  'event_name': eventName,
  'nama_event': eventName,
  'total_amount': totalAmount,
  'diskon_amount': diskonAmount,
  'platform_fee': platformFee,
  'final_amount': finalAmount,
  'status': status,
  'payment_expires_at': paymentExpiresAt,
  'payment_url': paymentUrl ?? '/payments/mock-pay/$orderCode',
  'items':
      items ??
      [
        {
          'categoryId': '1',
          'category_id': '1',
          'qty': 1,
          'harga': 1500000,
          'itemSubtotal': 1500000,
          'namaKategori': 'VIP Front Row',
        },
        {
          'categoryId': '2',
          'category_id': '2',
          'qty': 2,
          'harga': 500000,
          'itemSubtotal': 1000000,
          'namaKategori': 'Festival',
        },
      ],
};

Map<String, Object?> activeOrderResponse([Map<String, Object?>? order]) => {
  'success': true,
  'message': 'Active order ditemukan',
  'data': order ?? activeOrderJson(),
};

Map<String, Object?> activeOrderNullResponse() => {
  'success': true,
  'message': 'Tidak ada order aktif',
  'data': null,
};

/// Order aktif dengan payment_url absolut Xendit (untuk test jalur Xendit).
Map<String, Object?> activeOrderXenditJson({
  String orderCode = 'ORD-20261128-A1B2C3D4',
  String status = 'pending',
  String paymentUrl = 'https://checkout.xendit.co/web/abc123',
}) => activeOrderJson(
  orderCode: orderCode,
  status: status,
  paymentUrl: paymentUrl,
);

Map<String, Object?> orderDetailJson({
  String orderCode = 'ORD-20261128-A1B2C3D4',
  String status = 'pending',
  String? paymentUrl,
}) => activeOrderJson(orderCode: orderCode, status: status, paymentUrl: paymentUrl);

Map<String, Object?> orderDetailResponse({
  String orderCode = 'ORD-20261128-A1B2C3D4',
  String status = 'pending',
  String? paymentUrl,
}) => {
  'success': true,
  'message': 'Detail order',
  'data': orderDetailJson(orderCode: orderCode, status: status, paymentUrl: paymentUrl),
};

Map<String, Object?> mockPayJson({
  String orderCode = 'ORD-20261128-A1B2C3D4',
  String status = 'paid',
  int finalAmount = 1417500,
}) => {
  'order_code': orderCode,
  'status': status,
  'final_amount': finalAmount,
};

Map<String, Object?> mockPayResponse([
  Map<String, Object?>? result,
]) => {
  'success': true,
  'message': 'Pembayaran mock berhasil',
  'data': result ?? mockPayJson(),
};

Map<String, Object?> receiptJson({
  String orderCode = 'ORD-20261128-A1B2C3D4',
  String status = 'paid',
  int totalAmount = 1500000,
  int diskonAmount = 150000,
  int platformFee = 67500,
  int finalAmount = 1417500,
  String paymentMethod = 'MOCK',
  String paymentChannel = 'MOCK',
  String paidAt = '2026-11-28T10:20:00.000Z',
  String? eventName = 'Soundtix Fest 2026: The Grand Stage',
  List<Map<String, Object?>>? items,
}) => {
  'order_code': orderCode,
  'status': status,
  'total_amount': totalAmount,
  'diskon_amount': diskonAmount,
  'platform_fee': platformFee,
  'final_amount': finalAmount,
  'payment_method': paymentMethod,
  'payment_channel': paymentChannel,
  'paid_at': paidAt,
  'event_name': eventName,
  'items':
      items ??
      [
        {
          'categoryId': '1',
          'category_id': '1',
          'qty': 1,
          'harga': 1500000,
          'itemSubtotal': 1500000,
          'namaKategori': 'VIP Front Row',
        },
      ],
};

Map<String, Object?> receiptResponse([Map<String, Object?>? receipt]) => {
  'success': true,
  'message': 'Kuitansi',
  'data': receipt ?? receiptJson(),
};

Map<String, Object?> cancelResponse() => {
  'success': true,
  'message': 'Pesanan dibatalkan',
  'data': {'order_code': 'ORD-20261128-A1B2C3D4', 'status': 'cancelled'},
};

Map<String, Object?> syncPaymentResponse({
  String orderCode = 'ORD-20261128-A1B2C3D4',
  String status = 'paid',
}) => {
  'success': true,
  'message': 'Status pembayaran berhasil disinkronkan',
  // Bentuk respons backend: data = {sync_status, invoice_status, order}.
  'data': {
    'sync_status': switch (status) {
      'paid' => 'already_paid',
      'pending' => 'unchanged',
      _ => status,
    },
    'invoice_status': status.toUpperCase(),
    'order': activeOrderJson(orderCode: orderCode, status: status),
  },
};
