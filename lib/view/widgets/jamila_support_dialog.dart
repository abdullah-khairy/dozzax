import 'package:dozzax/constructor/communityAppConstructor.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/utils/currency_amounts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class JamilaSupportDialog extends StatefulWidget {
  const JamilaSupportDialog({super.key});

  static Future<JamilaPricingPlan?> show(BuildContext context) {
    return showModalBottomSheet<JamilaPricingPlan>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const JamilaSupportDialog(),
    );
  }

  @override
  State<JamilaSupportDialog> createState() => _JamilaSupportDialogState();
}

class _JamilaSupportDialogState extends State<JamilaSupportDialog> {
  bool _isLoading = true;
  List<JamilaPricingPlan> _plans = [];
  JamilaPricingPlan? _selectedPlan;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final plans = await JamilaPricingPlan.fetchActivePlans();
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _selectedPlan = plans.isEmpty
          ? null
          : plans.firstWhere(
              (plan) => plan.isPopular,
              orElse: () => plans.first,
            );
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final foreground = AppColors.text(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
            child: Row(
              children: [
                const Icon(Icons.support_agent, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'اختر الباقة للتواصل مع الإدارة',
                    style: GoogleFonts.lexend(
                      color: foreground,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _plans.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'لا توجد باقات متاحة حالياً. تواصل مع الإدارة للمساعدة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.secondaryText(context),
                        ),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'لا يوجد دفع إلكتروني داخل التطبيق. اختر الباقة وسنفتح محادثة الدعم برسالة تتضمن سعرها؛ لن يُضاف الرصيد إلا بعد مراجعة الإدارة وتسجيل العملية.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: foreground,
                            height: 1.45,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._plans.map((plan) {
                        final selected = plan.id == _selectedPlan?.id;
                        final egp = CurrencyAmounts.usdToEgp(plan.priceUsd);
                        return Card(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : isDark
                              ? AppColors.darkSurface
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : Theme.of(context).dividerColor,
                            ),
                          ),
                          child: ListTile(
                            onTap: () => setState(() => _selectedPlan = plan),
                            leading: Icon(
                              selected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: AppColors.primary,
                            ),
                            title: Text(
                              plan.title,
                              style: TextStyle(
                                color: foreground,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${plan.pointsAmount.toStringAsFixed(0)} جميلة · ${egp.toStringAsFixed(2)} ج.م',
                              style: TextStyle(
                                color: AppColors.secondaryText(context),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              16 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _selectedPlan == null
                    ? null
                    : () => Navigator.pop(context, _selectedPlan),
                icon: const Icon(Icons.chat_outlined),
                label: const Text('تواصل لطلب الباقة'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
