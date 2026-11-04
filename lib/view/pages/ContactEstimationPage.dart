import 'package:dozzax/constructor/requestConstructor.dart';
import 'package:dozzax/models/PdfService.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/l10n/app_localizations.dart';
import 'package:dozzax/utils/currency_amounts.dart';
import 'package:dozzax/l10n/string_extensions.dart';

import '../../models/requestClient.dart';

class ContactEstimationPage extends StatefulWidget {
  const ContactEstimationPage({Key? key}) : super(key: key);

  @override
  State<ContactEstimationPage> createState() => _ContactEstimationPageState();
}

class _ContactEstimationPageState extends State<ContactEstimationPage> {
  @override
  void initState() {
    super.initState();
    // جلب البيانات من السيرفر عند تحميل الصفحة
    Future.microtask(() => context.read<RequestClient>().fetchFeatures());
  }

  @override
  Widget build(BuildContext context) {
    // مراقبة التغييرات في كلاس المنطق
    final controller = context.watch<RequestClient>();

    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return SingleChildScrollView(
      child: Column(children: [_buildHeader(), _buildMainContent(controller)]),
    );
  }

  Widget _buildHeader() {
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Text(
            localizations.projectEstimator,
            style: GoogleFonts.lexend(
              color: AppColors.primary,
              letterSpacing: 4,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            localizations.tailorMade,
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: AppColors.text(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(RequestClient controller) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 950;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 60),
      child: isMobile
          ? Column(
              children: [
                _buildEstimationCard(controller),
                const SizedBox(height: 40),
                _buildContactForm(controller),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _buildEstimationCard(controller)),
                const SizedBox(width: 40),
                Expanded(flex: 2, child: _buildContactForm(controller)),
              ],
            ),
    );
  }

  Widget _buildEstimationCard(RequestClient controller) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.selectFeatures,
            style: GoogleFonts.lexend(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: controller.availableFeatures.asMap().entries.map((entry) {
              int index = entry.key;
              var feature = entry.value;
              return FilterChip(
                label: Text(feature.featureName),
                selected: feature.selected,
                onSelected: (val) => controller.toggleFeature(index, val),
                selectedColor: AppColors.primary.withOpacity(0.2),
                checkmarkColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 40),
          Text(
            localizations.uiuxComplexity,
            style: GoogleFonts.lexend(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Slider(
            value: controller.baseComplexity,
            min: 1.0,
            max: 2.5,
            divisions: 3,
            activeColor: AppColors.primary,
            onChanged: (val) => controller.updateComplexity(val),
          ),
          const SizedBox(height: 30),
          _buildResultDisplay(controller),
        ],
      ),
    );
  }

  Widget _buildResultDisplay(RequestClient controller) {
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(
            localizations.approxPrice,
            '${CurrencyAmounts.formatEgp(CurrencyAmounts.usdToEgp(controller.totalEstimate))}+',
          ),
          _statItem(localizations.deliveryTime, controller.totalWeeks),
        ],
      ),
    );
  }

  Widget _statItem(String label, String val) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.lexend(
            fontSize: 12,
            color: AppColors.secondaryText(context),
          ),
        ),
        Text(
          val,
          style: GoogleFonts.lexend(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildContactForm(RequestClient controller) {
    final localizations = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.finalizeRequest,
          style: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),
        _buildTextField(
          localizations.fullName,
          Icons.person_outline,
          controller: controller.nameController,
        ),
        const SizedBox(height: 15),
        _buildTextField(
          localizations.whatsappPhone,
          Icons.phone_outlined,
          isPhone: true,
          controller: controller.phoneController,
        ),
        const SizedBox(height: 15),
        _buildTextField(
          localizations.projectDetails,
          Icons.description_outlined,
          isMultiline: true,
          controller: controller.detailsController,
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          height: 65,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // زر الإرسال
              ElevatedButton(
                onPressed: controller.isSending
                    ? null
                    : () => _handleSubmit(controller),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: controller.isSending
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        AppLocalizations.of(context).submitRequest,
                        style: GoogleFonts.lexend(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
              // زر إنشاء PDF
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: () => PdfService.generateVisualQuotation(
                  RequestConstructor(
                    name: controller.nameController.text,
                    phone: controller.phoneController.text,
                    projectType: "Custom Development",
                    details: controller.detailsController.text,
                    features: controller.availableFeatures
                        .where((f) => f.selected)
                        .toList(),
                    teamMembers: [],
                  ),
                ), // استدعاء الخدمة هنا
                icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                label: Text(
                  "إنشاء عرض سعر PDF".tr(context),
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String hint,
    IconData icon, {
    bool isMultiline = false,
    bool isPhone = false,
    required TextEditingController controller,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextField(
      controller: controller,
      // إذا كان متعدد الأسطر، نجعله null ليتمدد تلقائياً، وإلا نثبته على سطر واحد
      maxLines: isMultiline ? null : 1,
      // في حالة تعدد الأسطر، يفضل جعل نوع لوحة المفاتيح multiline لتمكين زر Enter
      keyboardType: isMultiline
          ? TextInputType.multiline
          : (isPhone ? TextInputType.phone : TextInputType.text),
      style: TextStyle(color: AppColors.text(context), fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.secondaryText(context)),
        filled: true,
        fillColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        // تحسين الحواف لتناسب لغة تصميم Dozza X
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: AppColors.primary.withOpacity(0.5),
            width: 1,
          ),
        ),
        // إضافة Padding داخلي مريح للنصوص الطويلة
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
      ),
    );
  }

  void _handleSubmit(RequestClient controller) async {
    final localizations = AppLocalizations.of(context);
    final success = await controller.sendRequest();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? localizations.requestSentSuccess
                : localizations.requestSentFailed,
          ),
          backgroundColor: success ? AppColors.primary : Colors.redAccent,
        ),
      );
    }
  }
}
