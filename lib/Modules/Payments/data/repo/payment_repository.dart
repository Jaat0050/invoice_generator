import '../../../Invoices/data/model/invoice_model.dart';
import '../../../Invoices/data/repo/invoice_repository.dart';
import '../model/payment_model.dart';

class PaymentRecordItem {
  final PaymentModel payment;
  final InvoiceModel invoice;

  const PaymentRecordItem({required this.payment, required this.invoice});
}

class PaymentRepository {
  final InvoiceRepository _invoiceRepository;

  PaymentRepository({InvoiceRepository? invoiceRepository})
      : _invoiceRepository = invoiceRepository ?? InvoiceRepository();

  Future<List<PaymentRecordItem>> getPaymentHistory({PaymentMethod? methodFilter}) async {
    final invoices = await _invoiceRepository.getInvoices();
    final List<PaymentRecordItem> results = [];
    for (final inv in invoices) {
      for (final p in inv.payments) {
        if (methodFilter == null || p.method == methodFilter) {
          results.add(PaymentRecordItem(payment: p, invoice: inv));
        }
      }
    }
    results.sort((a, b) => b.payment.paymentDate.compareTo(a.payment.paymentDate));
    return results;
  }

  Future<InvoiceModel> recordPayment({
    required int invoiceId,
    required double amount,
    required PaymentMethod method,
    DateTime? paymentDate,
    String? transactionId,
    String? note,
  }) {
    return _invoiceRepository.recordPayment(
      invoiceId: invoiceId,
      amount: amount,
      method: method,
      paymentDate: paymentDate,
      transactionId: transactionId,
      note: note,
    );
  }
}
