import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/stripe_config.dart';

class StripeServices {

  static const Map<String, String> _testTokens = {

    '1452456428945213': 'tok_visa',
    '5236458798541256': 'tok_visa_debit',
    '3596598754125638': 'tok_mastercard',
    '7845415284105862': 'tok_mastercard_debit',
    '1254631458795412': 'tok_chargeDecline',
    '1720271817652378': 'tok_chargedDeclineInsufficientFunds',
  };
  static Future<Map<String, dynamic>> processPayment ({

    required double amount,
    required String cardNumber,
    required String expMonth,
    required String expYear,
    required String cvc,
}) async {
    final amountInCentavos = (amount * 100).round().toString();
    final cleanCard = cardNumber.replaceAll('', '');
    final token = _testTokens[cleanCard];

    if (token == null) {
      return <String, dynamic> {
      'success': false, 'error': 'unknown test card'};
  }

    try{

      final response = await http.post(
        Uri.parse('${StripeConfig.apiUrl}/payment_intents'),
        headers: <String, String>{
          'Authorization' : 'Bearer ${StripeConfig.secretKey}',
          'Content-Type' : 'application/x-www-form-urlencoded',
        },
        body: <String, String> {
          'amount' : amountInCentavos,
          'currency' : 'php',
          'payment_method_types[]' : 'card',
          'payment_method_data[type]' : 'card',
          'payment_method_data[card][token]' : token,
          'confirm' : 'true',
        },
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data['status'] == 'succeeded') {
        return <String, dynamic> {
          'success' : true,
          'id' : data['id'].toString(),
          'amount' : (data['amount']as num)/ 100,
          'staus' : data['status'].toString(),
        };
      } else {
        final errorMsg = data['error'] is Map
        ? (data['error'] as Map)['message']?.toString() ?? 'Payment Failed'
        : 'Payment Failed';
        return<String, dynamic>{'success' : false, 'error': errorMsg};
      }
    } catch (e) {
    return <String, dynamic>{'success' : false, 'error': e.toString()};
    }
  }
}