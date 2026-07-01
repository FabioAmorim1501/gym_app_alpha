import 'dart:developer' as developer;

import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:gym_app_alpha/src/services/firestore_service.dart';

class PaymentService {
  final Stripe _stripe;
  final FirestoreService _firestoreService;

  PaymentService({Stripe? stripe, FirestoreService? firestoreService})
      : _stripe = stripe ?? Stripe.instance,
        _firestoreService = firestoreService ?? FirestoreService();

  Future<void> makePayment(String userId) async {
    try {
      // 1. create payment intent on the server
      final clientSecret = await _firestoreService.createPaymentIntent(
        userId: userId,
        amount: 1000,
      );
      // 2. initialize the payment sheet
      await _stripe.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Your Merchant Name',
        ),
      );
      // 3. display the payment sheet.
      await _stripe.presentPaymentSheet();
    } catch (e, stackTrace) {
      // 🛡️ Sentinel: Securely log the original error internally to avoid an error black hole.
      developer.log('Payment processing failed',
          error: e, stackTrace: stackTrace, name: 'PaymentService');
      // 🛡️ Sentinel: Removed rethrow to prevent leaking sensitive stack traces
      // Throws a generic exception instead
      throw Exception('Payment processing failed. Please try again later.');
    }
  }
}
