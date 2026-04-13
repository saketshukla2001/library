import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../routes/app_routes.dart';

class CheckoutScreen extends StatefulWidget {
  final String planId;
  final String title;
  final double amount;

  const CheckoutScreen({
    super.key,
    required this.planId,
    required this.title,
    required this.amount,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late Razorpay _razorpay;
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _openCheckout() {
    final int amountInPaise = (widget.amount * 100).toInt();

    var options = {
      'key': 'rzp_test_L96fF7vkpakUq7', // Razorpay test key
      'amount': amountInPaise,
      'currency': 'INR',
      'name': 'Library Subscription',
      'description': 'Plan: ${widget.title}',
      'prefill': {'contact': '', 'email': ''},
    };

    try {
      setState(() => _processing = true);
      _razorpay.open(options);
    } catch (e) {
      setState(() => _processing = false);
      debugPrint('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error opening checkout')));
    }
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    setState(() => _processing = false);
    // Navigator.pushNamed(context, AppRoutes.addHall);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Payment Successful! Payment ID: ${response.paymentId}')));
    // You can navigate or mark subscription active here
  }

  void _handleError(PaymentFailureResponse response) {
    setState(() => _processing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Payment Failed: ${response.code} - ${response.message}')));
  }

  void _handleWallet(ExternalWalletResponse response) {
    setState(() => _processing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('External Wallet Selected: ${response.walletName}')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: ElevatedButton(
          onPressed: _processing ? null : _openCheckout,
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              padding:
              const EdgeInsets.symmetric(vertical: 14, horizontal: 30)),
          child: _processing
              ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2),
          )
              : Container(
            width: 120,
                height: 80,
                child: Column(
                  children: [
                    Text('Plan Id :  ${widget.planId.toString()}', style: TextStyle(color: Colors.white),),
                    Text('Title :  ${widget.title.toString()}', style: TextStyle(color: Colors.white),),
                    Text('Pay ₹${widget.amount.toStringAsFixed(2)}', style: TextStyle(color: Colors.white),),
                  ],
                ),
              ),
        ),
      ),
    );
  }
}