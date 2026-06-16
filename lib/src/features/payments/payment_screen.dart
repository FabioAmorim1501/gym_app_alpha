import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gym_app_alpha/src/services/payment_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, PaymentService? paymentService})
      : _paymentService = paymentService;

  final PaymentService? _paymentService;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final PaymentService _paymentService;
  User? _user;
  final ValueNotifier<bool> _isProcessingPayment = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _paymentService = widget._paymentService ?? PaymentService();
    _user = FirebaseAuth.instance.currentUser;
  }

  @override
  void dispose() {
    // ⚡ Bolt: Disposing ValueNotifier to prevent memory leaks.
    _isProcessingPayment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: Center(
        // ⚡ Bolt: Use ValueListenableBuilder instead of setState to avoid rebuilding the entire screen, while preventing double-taps on expensive operations.
        child: ValueListenableBuilder<bool>(
          valueListenable: _isProcessingPayment,
          builder: (context, isProcessing, child) {
            return ElevatedButton(
              onPressed: isProcessing
                  ? null
                  : () async {
                      if (_user != null) {
                        _isProcessingPayment.value = true;
                        try {
                          await _paymentService.makePayment(_user!.uid);
                        } finally {
                          if (mounted) {
                            _isProcessingPayment.value = false;
                          }
                        }
                      } else {
                        // Handle user not logged in
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'You must be logged in to make a payment.'),
                          ),
                        );
                      }
                    },
              child: isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Make Payment'),
            );
          },
        ),
      ),
    );
  }
}
