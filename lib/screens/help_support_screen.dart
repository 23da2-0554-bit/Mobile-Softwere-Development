import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../models/providers.dart';
import '../services/firestore_service.dart';
import '../utils/app_theme.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  
  String _selectedCategory = 'General Inquiry';
  bool _submitting = false;

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How long does shipping/delivery take?',
      'answer': 'For premium delivery within the country, orders are processed within 1-2 business days and delivered within 3-5 business days. International orders can take 7-14 business days.'
    },
    {
      'question': 'What is your returns and exchange policy?',
      'answer': 'We offer a 14-day hassle-free return and exchange policy on all unworn items with tags intact. Please visit your orders page or contact support to start a return.'
    },
    {
      'question': 'Can I modify or cancel my order after placing it?',
      'answer': 'To maintain quick dispatch times, order modifications and cancellations are only possible within 30 minutes of placing the order. Please contact our support hotline immediately.'
    },
    {
      'question': 'How do I care for my silk and embroidered garments?',
      'answer': 'We highly recommend professional dry cleaning for all our luxury silk and heavily embroidered garments (like Gowns and Shararas) to preserve the delicate hand-crafted work.'
    },
    {
      'question': 'Are the sizes true to standard measurements?',
      'answer': 'Yes, our outfits are tailored to standard sizes. You can view our comprehensive size chart on any product detail page to find your perfect fit.'
    },
  ];

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = context.read<AuthProvider>();
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showSnack('You must be logged in to submit a ticket.', isError: true);
      return;
    }

    setState(() => _submitting = true);

    try {
      final name = userProvider.user?.name ?? currentUser.displayName ?? 'User';
      final email = userProvider.user?.email ?? currentUser.email ?? 'No email';

      await FirestoreService().submitSupportTicket(
        uid: currentUser.uid,
        email: email,
        name: name,
        category: _selectedCategory,
        subject: _subjectCtrl.text.trim(),
        message: _messageCtrl.text.trim(),
      );

      if (!mounted) return;
      _showSnack('Your query has been submitted! We will respond shortly.', isError: false);
      
      _subjectCtrl.clear();
      _messageCtrl.clear();
      setState(() => _selectedCategory = 'General Inquiry');
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
      ]),
      backgroundColor: isError ? Colors.red.shade700 : AppColors.tealMid,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HELP & SUPPORT'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Intro Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.tealDeep, AppColors.tealMid],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.tealDeep.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How can we help you?',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.tealPale,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Our luxury support team is dedicated to offering you the finest experience.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.tealFaint,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10),
                  Icon(
                    Icons.support_agent_rounded,
                    size: 56,
                    color: AppColors.tealPale,
                  )
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Quick Contact Section
            const Text(
              'QUICK CONTACT',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _contactCard(
                    icon: Icons.email_outlined,
                    label: 'Email Support',
                    val: 'support@asfafashion.com',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _contactCard(
                    icon: Icons.phone_outlined,
                    label: 'Call Hotline',
                    val: '+1 (800) 555-ASFA',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // FAQs Section
            const Text(
              'FREQUENTLY ASKED QUESTIONS',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _faqs.length,
              itemBuilder: (ctx, index) {
                final faq = _faqs[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 2,
                  child: ExpansionTile(
                    title: Text(
                      faq['question']!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                        child: Text(
                          faq['answer']!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMid,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 28),

            // Submit Ticket Form Section
            const Text(
              'SUBMIT A SUPPORT REQUEST',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.ivoryDark),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      items: ['General Inquiry', 'Order Status', 'Payment Issue', 'Return / Refund', 'Feedback']
                          .map((val) => DropdownMenuItem(value: val, child: Text(val, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Subject',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _subjectCtrl,
                      decoration: const InputDecoration(
                        hintText: 'E.g., Size exchange request',
                        hintStyle: TextStyle(fontSize: 12),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please enter a subject';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Message / Description',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _messageCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Describe your query in detail...',
                        hintStyle: TextStyle(fontSize: 12),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please enter a message';
                        }
                        if (v.trim().length < 10) {
                          return 'Message must be at least 10 characters long';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submitTicket,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: AppColors.tealMid,
                          disabledBackgroundColor: AppColors.tealMid.withValues(alpha: 0.5),
                        ),
                        child: _submitting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'SUBMIT QUERY',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                  fontSize: 12,
                                  color: AppColors.tealPale,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contactCard({required IconData icon, required String label, required String val}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.ivoryDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.tealNormal, size: 24),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textMid,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
