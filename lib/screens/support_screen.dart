import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shineon_car_wash/models/support_request.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({required this.session, super.key});

  final AppSession session;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  static const _supportPhone = '+919876543210';
  static const _supportEmail = 'support@shineonwash.com';

  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _type = 'Question';
  bool _submitting = false;
  late Future<List<SupportRequest>> _requestsFuture;

  @override
  void initState() {
    super.initState();
    _requestsFuture = _loadRequests();
  }

  Future<List<SupportRequest>> _loadRequests() async {
    if (!widget.session.isAuthenticated) return const <SupportRequest>[];
    return widget.session.getSupportRequests();
  }

  void _reload() {
    setState(() {
      _requestsFuture = _loadRequests();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _launchPhone() async {
    final uri = Uri(scheme: 'tel', path: _supportPhone);
    final ok = await launchUrl(uri);
    if (!ok && mounted) {
      _showSnack('Could not open phone app.');
    }
  }

  Future<void> _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': 'ShineOn Support Request',
      },
    );
    final ok = await launchUrl(uri);
    if (!ok && mounted) {
      _showSnack('Could not open email app.');
    }
  }

  Future<void> _submit() async {
    if (!widget.session.isAuthenticated) {
      _showSnack('Please sign in to submit a support request.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      await widget.session.submitSupportRequest(
        type: _type,
        subject: _subjectController.text,
        message: _messageController.text,
      );
      _subjectController.clear();
      _messageController.clear();
      if (!mounted) return;
      _showSnack('Your support request was submitted.');
      _reload();
    } on AuthException catch (e) {
      if (!mounted) return;
      _showSnack(e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: AppPage(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            Text('How can we help?', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Find quick answers, contact us, or send a support request.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),

            Text('Contact us', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    onTap: _launchPhone,
                    child: Column(
                      children: [
                        const AppIconTile(icon: Icons.phone_outlined, size: 48, iconSize: 24),
                        const SizedBox(height: AppSpacing.sm),
                        Text('Call us', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(_supportPhone, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppCard(
                    onTap: _launchEmail,
                    child: Column(
                      children: [
                        const AppIconTile(icon: Icons.email_outlined, size: 48, iconSize: 24),
                        const SizedBox(height: AppSpacing.sm),
                        Text('Email us', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(_supportEmail, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),
            Text('FAQs', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            const _FaqItem(
              question: 'How do I book a car wash?',
              answer: 'Choose a service/package, select your vehicle and address, pick an available date and time slot, then confirm payment to place your booking.',
            ),
            const _FaqItem(
              question: 'Where can I track my booking?',
              answer: 'Open Bookings, select your booking, and view the tracking timeline. Use refresh to see the latest backend/admin status updates.',
            ),
            const _FaqItem(
              question: 'Can I reschedule or cancel?',
              answer: 'Contact support with your booking ID. If a booking is cancelled by admin/support, you will receive a cancellation notification.',
            ),
            const _FaqItem(
              question: 'What payment methods are supported?',
              answer: 'We support UPI, debit card, credit card and net banking in INR. Payment is verified securely before booking confirmation.',
            ),

            const SizedBox(height: AppSpacing.xl),
            Text('Send a support request', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              user == null
                  ? 'Sign in to submit a request linked to your account.'
                  : 'Your request will be saved to your ShineOn account (${user.email}).',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(labelText: 'Request type'),
                      items: const [
                        DropdownMenuItem(value: 'Question', child: Text('Question')),
                        DropdownMenuItem(value: 'Complaint', child: Text('Complaint')),
                        DropdownMenuItem(value: 'Feedback', child: Text('Service feedback')),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? 'Question'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _subjectController,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().length < 3) ? 'Please enter a short subject.' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        alignLabelWithHint: true,
                        hintText: 'Describe your question, complaint, or feedback...',
                      ),
                      minLines: 4,
                      maxLines: 6,
                      validator: (v) => (v == null || v.trim().length < 10) ? 'Please provide a bit more detail (at least 10 characters).' : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: _submitting ? 'Submitting...' : 'Submit request',
                      onPressed: _submitting ? null : _submit,
                      icon: Icons.send_rounded,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
            Text('Your support requests', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            FutureBuilder<List<SupportRequest>>(
              future: _requestsFuture,
              builder: (context, snapshot) {
                if (!widget.session.isAuthenticated) {
                  return AppCard(
                    child: Text('Sign in to view your support requests.', style: Theme.of(context).textTheme.bodyMedium),
                  );
                }
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final items = snapshot.data ?? const <SupportRequest>[];
                if (items.isEmpty) {
                  return AppCard(
                    child: Text('No support requests yet.', style: Theme.of(context).textTheme.bodyMedium),
                  );
                }
                return Column(
                  children: [
                    for (final r in items) ...[
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(r.subject, style: Theme.of(context).textTheme.titleMedium)),
                                AppBadge(
                                  label: r.type.toUpperCase(),
                                  backgroundColor: AppColors.silverLight,
                                  foregroundColor: AppColors.deepBlue,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(r.message, style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '${r.status} · ${r.createdAt.toLocal().day}/${r.createdAt.toLocal().month}/${r.createdAt.toLocal().year}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
          childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          title: Text(question, style: Theme.of(context).textTheme.titleMedium),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(answer, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}
