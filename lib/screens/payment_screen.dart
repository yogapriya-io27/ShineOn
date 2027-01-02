import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/payment.dart';
import 'package:shineon_car_wash/models/pricing_breakdown.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    required this.session,
    required this.pricing,
    required this.description,
    super.key,
  });

  final AppSession session;
  final PricingBreakdown pricing;
  final String description;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _method = PaymentMethod.upi;
  final _upiController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _bankController = TextEditingController();
  bool _isProcessing = false;
  String? _error;

  @override
  void dispose() {
    _upiController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _bankController.dispose();
    super.dispose();
  }

  String? _validate() {
    switch (_method) {
      case PaymentMethod.upi:
        final v = _upiController.text.trim();
        if (v.isEmpty || !v.contains('@') || v.length < 5) {
          return 'Enter a valid UPI ID (e.g. name@bank).';
        }
        return null;
      case PaymentMethod.debitCard:
      case PaymentMethod.creditCard:
        final number = _cardNumberController.text.replaceAll(RegExp(r'\s+'), '');
        if (number.length < 12 || number.length > 19 || int.tryParse(number) == null) {
          return 'Enter a valid card number.';
        }
        final expiry = _cardExpiryController.text.trim();
        if (!RegExp(r'^(0[1-9]|1[0-2])\/?([0-9]{2})$').hasMatch(expiry)) {
          return 'Enter a valid expiry date (MM/YY).';
        }
        return null;
      case PaymentMethod.netBanking:
        if (_bankController.text.trim().isEmpty) {
          return 'Please select or enter your bank name.';
        }
        return null;
    }
  }

  Future<void> _handlePay({bool simulateFailure = false, bool simulateCancel = false}) async {
    final validationError = _validate();
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }
    final user = widget.session.currentUser;
    if (user == null) {
      setState(() => _error = 'Please sign in to continue payment.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _error = null;
    });

    try {
      final order = await widget.session.createPaymentOrder(
        userId: user.id,
        amountInr: widget.pricing.total,
        description: widget.description,
      );

      // Simulate gateway response (in production this comes from the gateway SDK).
      final status = simulateCancel
          ? PaymentStatus.cancelled
          : (simulateFailure ? PaymentStatus.failed : PaymentStatus.success);
      final paymentId = 'pay_${DateTime.now().microsecondsSinceEpoch}';
      final signature = widget.session.createGatewaySignature(
        orderId: order.orderId,
        paymentId: paymentId,
        status: status,
        amountInr: order.amountInr,
      );

      final verified = await widget.session.verifyPayment(
        userId: user.id,
        verification: PaymentVerification(
          orderId: order.orderId,
          paymentId: paymentId,
          method: _method,
          status: status,
          signature: signature,
          failureReason: simulateFailure ? 'Payment was declined by the bank.' : null,
        ),
      );

      if (!mounted) return;
      if (verified.status == PaymentStatus.success) {
        Navigator.of(context).pop<PaymentOrder>(verified);
        return;
      }
      if (verified.status == PaymentStatus.cancelled) {
        setState(() {
          _isProcessing = false;
          _error = 'Payment was cancelled. No amount was charged.';
        });
        return;
      }
      setState(() {
        _isProcessing = false;
        _error = 'Payment failed. No amount was charged. Please try again.';
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _error = 'Unable to process payment right now. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Secure payment')),
      body: AppPage(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            AppCard(
              color: AppColors.silverMist,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Amount payable', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '₹${widget.pricing.total}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.royalBlue,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Currency: INR (₹) • Secure backend verification',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Payment method', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            _MethodTile(
              title: 'UPI',
              subtitle: 'Pay with any UPI app ID',
              icon: Icons.account_balance_wallet_outlined,
              selected: _method == PaymentMethod.upi,
              onTap: () => setState(() => _method = PaymentMethod.upi),
            ),
            const SizedBox(height: AppSpacing.sm),
            _MethodTile(
              title: 'Debit card',
              subtitle: 'Visa, RuPay, Mastercard',
              icon: Icons.credit_card_outlined,
              selected: _method == PaymentMethod.debitCard,
              onTap: () => setState(() => _method = PaymentMethod.debitCard),
            ),
            const SizedBox(height: AppSpacing.sm),
            _MethodTile(
              title: 'Credit card',
              subtitle: 'Visa, RuPay, Mastercard',
              icon: Icons.credit_score_outlined,
              selected: _method == PaymentMethod.creditCard,
              onTap: () => setState(() => _method = PaymentMethod.creditCard),
            ),
            const SizedBox(height: AppSpacing.sm),
            _MethodTile(
              title: 'Net banking',
              subtitle: 'Pay from your bank account',
              icon: Icons.account_balance_outlined,
              selected: _method == PaymentMethod.netBanking,
              onTap: () => setState(() => _method = PaymentMethod.netBanking),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_method == PaymentMethod.upi)
              TextField(
                controller: _upiController,
                decoration: const InputDecoration(
                  labelText: 'UPI ID',
                  hintText: 'yourname@upi',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
              ),
            if (_method == PaymentMethod.debitCard || _method == PaymentMethod.creditCard) ...[
              TextField(
                controller: _cardNumberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Card number',
                  hintText: 'XXXX XXXX XXXX XXXX',
                  prefixIcon: Icon(Icons.credit_card_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _cardExpiryController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Expiry (MM/YY)',
                  hintText: 'MM/YY',
                  prefixIcon: Icon(Icons.date_range_outlined),
                ),
              ),
            ],
            if (_method == PaymentMethod.netBanking)
              TextField(
                controller: _bankController,
                decoration: const InputDecoration(
                  labelText: 'Bank name',
                  hintText: 'e.g. HDFC Bank',
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppCard(
                color: AppColors.error.withValues(alpha: 0.08),
                borderColor: AppColors.error.withValues(alpha: 0.35),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(_error!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.error, fontWeight: FontWeight.w600)),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: _isProcessing ? 'Verifying payment…' : 'Pay ₹${widget.pricing.total}',
              icon: _isProcessing ? null : Icons.lock_outline_rounded,
              onPressed: _isProcessing ? null : () => _handlePay(),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Cancel payment',
              variant: AppButtonVariant.outline,
              onPressed: _isProcessing ? null : () => _handlePay(simulateCancel: true),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: _isProcessing ? null : () => _handlePay(simulateFailure: true),
              child: const Text('Simulate payment failure'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Payments are processed in INR and verified by the backend before booking confirmation. Duplicate successful transactions are blocked.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({required this.title, required this.subtitle, required this.icon, required this.selected, required this.onTap});
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.royalBlue : AppColors.border,
      color: selected ? AppColors.royalBlue.withValues(alpha: 0.04) : AppColors.surface,
      child: Row(
        children: [
          Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.royalBlue : AppColors.silver),
          const SizedBox(width: AppSpacing.sm),
          Icon(icon, color: AppColors.royalBlue),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ],
      ),
    );
  }
}
