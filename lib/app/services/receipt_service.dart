import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/payment.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class ReceiptService {
  final SupabaseClient _supabase = Supabase.instance.client;

  ReceiptService();

  /// 生成支付收据并返回PDF文件路径
  Future<String> generateReceipt(
    Payment payment,
    Tenant tenant,
    Property property,
  ) async {
    try {
      // 在实际应用中，这里会生成一个真正的PDF文件
      // 为简化起见，我们创建一个文本文件作为示例
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'receipt_${payment.id}_${DateTime.now().millisecondsSinceEpoch}.txt';
      final filePath = '${directory.path}/$fileName';
      
      final receiptContent = _generateReceiptContent(payment, tenant, property);
      
      final file = File(filePath);
      await file.writeAsString(receiptContent);
      
      return filePath;
    } catch (e) {
      throw Exception('Erreur lors de la génération du reçu: $e');
    }
  }

  /// 生成收据内容
  String _generateReceiptContent(
    Payment payment,
    Tenant tenant,
    Property property,
  ) {
    final StringBuffer buffer = StringBuffer();
    
    buffer.writeln('======= REÇU DE PAIEMENT =======');
    buffer.writeln('');
    buffer.writeln('Dëkkuwaay - Gestion Immobilière');
    buffer.writeln('');
    buffer.writeln('ID du reçu: ${payment.id}');
    buffer.writeln('Date d\'émission: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}');
    buffer.writeln('');
    buffer.writeln('======= INFORMATIONS DU LOCATAIRE =======');
    buffer.writeln('Nom: ${tenant.name}');
    buffer.writeln('Email: ${tenant.email}');
    buffer.writeln('Téléphone: ${tenant.phone}');
    buffer.writeln('');
    buffer.writeln('======= INFORMATIONS DE LA PROPRIÉTÉ =======');
    buffer.writeln('Nom: ${property.name}');
    buffer.writeln('Localisation: ${property.location}');
    buffer.writeln('');
    buffer.writeln('======= DÉTAILS DU PAIEMENT =======');
    buffer.writeln('Montant: ${payment.amount.toStringAsFixed(0)} FCFA');
    buffer.writeln('Date du paiement: ${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}');
    buffer.writeln('Mode de paiement: ${payment.paymentMethod}');
    buffer.writeln('Statut: ${_getStatusText(payment.status)}');
    buffer.writeln('');
    buffer.writeln('======= MENTIONS LÉGALES =======');
    buffer.writeln('Ce reçu atteste du paiement effectué');
    buffer.writeln('pour la location de la propriété mentionnée ci-dessus.');
    buffer.writeln('');
    buffer.writeln('Signature: _____________________');
    buffer.writeln('');
    buffer.writeln('Merci pour votre confiance!');
    
    return buffer.toString();
  }

  /// 获取支付状态的可读文本
  String _getStatusText(String status) {
    switch (status) {
      case 'paid':
        return 'Payé';
      case 'pending':
        return 'En attente';
      case 'overdue':
        return 'En retard';
      default:
        return status;
    }
  }

  /// 将收据URL保存到支付记录中
  Future<void> saveReceiptUrl(String paymentId, String receiptUrl) async {
    try {
      await _supabase
          .from('payments')
          .update({'receipt_url': receiptUrl})
          .eq('id', paymentId);
    } catch (e) {
      throw Exception('Erreur lors de l\'enregistrement de l\'URL du reçu: $e');
    }
  }
}