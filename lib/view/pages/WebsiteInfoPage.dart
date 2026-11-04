import 'package:dozzax/constructor/communityAppConstructor.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/utils/currency_amounts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum WebsiteInfoType { about, terms, refunds, privacy, shipping, checkout }

class WebsiteInfoPage extends StatelessWidget {
  final WebsiteInfoType type;

  const WebsiteInfoPage({super.key, required this.type});

  bool _isEnglish(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en';

  @override
  Widget build(BuildContext context) {
    final isEnglish = _isEnglish(context);
    final content = _content(isEnglish);
    return Scaffold(
      appBar: AppBar(title: Text(content.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                content.intro,
                style: GoogleFonts.lexend(
                  fontSize: 16,
                  height: 1.7,
                  color: AppColors.secondaryText(context),
                ),
              ),
              const SizedBox(height: 20),
              if (type == WebsiteInfoType.checkout)
                const _CheckoutPlans()
              else
                ...content.sections.map(
                  (section) =>
                      _InfoSection(title: section.title, body: section.body),
                ),
              if (type == WebsiteInfoType.checkout)
                ...content.sections.map(
                  (section) =>
                      _InfoSection(title: section.title, body: section.body),
                ),
              if (type == WebsiteInfoType.checkout) ...[
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => Navigator.pushNamed(context, '/community'),
                  child: Text(
                    isEnglish
                        ? 'View packages and contact support'
                        : 'عرض الباقات والتواصل مع الدعم',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _ContactCard(isEnglish: isEnglish),
            ],
          ),
        ),
      ),
    );
  }

  _PageContent _content(bool en) {
    switch (type) {
      case WebsiteInfoType.about:
        return _PageContent(
          title: en ? 'About Us' : 'من نحن',
          intro: en
              ? 'Dozza X is a digital technology business based in Giza, Egypt.'
              : 'دوزا إكس نشاط تقني رقمي مقره الجيزة، مصر.',
          sections: [
            _InfoSectionData(
              en ? 'What we do' : 'ما نقدمه',
              en
                  ? 'We build mobile and web software, provide digital software products, and operate a community platform for software projects and testing.'
                  : 'نطوّر تطبيقات الهواتف والويب، ونقدم منتجات برمجية رقمية، وندير منصة مجتمعية للمشروعات البرمجية واختبارها.',
            ),
            _InfoSectionData(
              en ? 'Our location' : 'موقعنا',
              en
                  ? 'Giza, Egypt. Contact us by email or phone using the details below.'
                  : 'الجيزة، مصر. يمكنكم التواصل معنا عبر البريد الإلكتروني أو الهاتف الموضحين أدناه.',
            ),
          ],
        );
      case WebsiteInfoType.terms:
        return _PageContent(
          title: en ? 'Terms and Conditions' : 'الشروط والأحكام',
          intro: en
              ? 'These terms apply when you use the Dozza X website, digital products, and services.'
              : 'تسري هذه الشروط عند استخدام موقع دوزا إكس ومنتجاته الرقمية وخدماته.',
          sections: [
            _InfoSectionData(
              en
                  ? 'Accounts and acceptable use'
                  : 'الحسابات والاستخدام المقبول',
              en
                  ? 'Provide accurate account information and keep your sign-in details secure. Do not misuse the website, interfere with its operation, or use it for unlawful activity.'
                  : 'قدّم بيانات حساب صحيحة وحافظ على سرية بيانات تسجيل الدخول. يُمنع إساءة استخدام الموقع أو تعطيل عمله أو استخدامه في نشاط غير قانوني.',
            ),
            _InfoSectionData(
              en ? 'Orders, services, and payment' : 'الطلبات والخدمات والدفع',
              en
                  ? 'Digital credit package prices are shown before a request. Package requests are handled by support chat and credited only after staff verify receipt. Custom development scope, deliverables, schedule, and price are confirmed in the applicable written quotation or agreement.'
                  : 'تظهر أسعار باقات الرصيد الرقمي قبل الطلب. تتم طلبات الباقات عبر محادثة الدعم ولا يُضاف الرصيد إلا بعد تحقق الإدارة من استلام المبلغ. ويُحدد نطاق التطوير المخصص ومخرجاته وجدوله وسعره في عرض السعر أو الاتفاق المكتوب.',
            ),
            _InfoSectionData(
              en
                  ? 'Digital content and third-party services'
                  : 'المحتوى الرقمي والخدمات الخارجية',
              en
                  ? 'Use digital credits and products only as described on the relevant page. Third-party platforms and services may have their own terms and availability. Intellectual-property rights for custom work are governed by the applicable written agreement.'
                  : 'استخدم الأرصدة والمنتجات الرقمية وفق الوصف المنشور للمنتج. وقد تخضع المنصات والخدمات الخارجية لشروطها وتوافرها الخاص. وتخضع حقوق الملكية الفكرية للأعمال المخصصة للاتفاق المكتوب ذي الصلة.',
            ),
            _InfoSectionData(
              en
                  ? 'Changes and applicable rights'
                  : 'التعديلات والحقوق المقررة',
              en
                  ? 'We may update these terms by publishing a revised version on this page. Nothing in these terms limits rights that cannot be excluded under applicable Egyptian law.'
                  : 'قد نحدّث هذه الشروط بنشر نسخة معدلة على هذه الصفحة. ولا تنتقص هذه الشروط من أي حقوق لا يجوز استبعادها بموجب القوانين المصرية المعمول بها.',
            ),
          ],
        );
      case WebsiteInfoType.refunds:
        return _PageContent(
          title: en ? 'Refund Policy' : 'سياسة الاسترداد',
          intro: en
              ? 'This policy covers purchases of Dozza X digital products and services.'
              : 'توضح هذه السياسة أحكام مشتريات منتجات وخدمات دوزا إكس الرقمية.',
          sections: [
            _InfoSectionData(
              en ? 'Digital purchases' : 'المشتريات الرقمية',
              en
                  ? 'Confirmed purchases are final, non-refundable, and non-exchangeable. This does not limit rights that must be provided by applicable law.'
                  : 'جميع المشتريات المؤكدة نهائية وغير قابلة للاسترداد أو الاستبدال. ولا يخل ذلك بالحقوق التي يوجبها القانون المعمول به.',
            ),
            _InfoSectionData(
              en ? 'Incorrect or duplicate charges' : 'الخصم الخاطئ أو المكرر',
              en
                  ? 'If you sent a package request and have not received an update, contact support through chat. Do not send card details or passwords in chat.'
                  : 'إذا أرسلت طلب باقة ولم يصلك تحديث، تواصل معنا من خلال محادثة الدعم. لا ترسل بيانات بطاقتك أو كلمات المرور في المحادثة.',
            ),
            _InfoSectionData(
              en ? 'How to contact us' : 'كيفية التواصل',
              en
                  ? 'Contact support@dozzax.com or +20 127 415 8070 and include the package name and transfer reference, if available. Do not send your full card number or security code.'
                  : 'راسل support@dozzax.com أو اتصل على +20 127 415 8070 مع ذكر اسم الباقة ومرجع التحويل إن وجد. لا ترسل رقم البطاقة كاملًا أو رمز الأمان.',
            ),
          ],
        );
      case WebsiteInfoType.privacy:
        return _PageContent(
          title: en ? 'Privacy Policy' : 'سياسة الخصوصية',
          intro: en
              ? 'This policy explains how Dozza X handles information when you use the website and its services.'
              : 'توضح هذه السياسة كيفية تعامل دوزا إكس مع المعلومات عند استخدام الموقع وخدماته.',
          sections: [
            _InfoSectionData(
              en ? 'Information we use' : 'المعلومات التي نستخدمها',
              en
                  ? 'We may process account and contact details, project requests and messages, service usage data, and package request references needed to provide support and review account credits.'
                  : 'قد نعالج بيانات الحساب والتواصل، وطلبات المشروعات والرسائل، وبيانات استخدام الخدمة، ومراجع طلبات الباقات اللازمة لتقديم الدعم ومراجعة الأرصدة.',
            ),
            _InfoSectionData(
              en ? 'Why we use it' : 'أغراض الاستخدام',
              en
                  ? 'We use information to provide and secure the service, process orders, respond to support requests, and meet applicable legal obligations. We do not sell personal information.'
                  : 'نستخدم المعلومات لتقديم الخدمة وتأمينها ومعالجة الطلبات والرد على طلبات الدعم والوفاء بالالتزامات القانونية المعمول بها. لا نبيع البيانات الشخصية.',
            ),
            _InfoSectionData(
              en
                  ? 'Service providers and payment data'
                  : 'مزودو الخدمة وبيانات الدفع',
              en
                  ? 'We use service providers, including Supabase and Firebase, to operate the service. Package requests are handled through support chat; do not send full card numbers, security codes, passwords, or one-time codes in chat.'
                  : 'نستعين بمزودي خدمات، منهم Supabase وFirebase، لتشغيل الخدمة. تتم طلبات الباقات عبر محادثة الدعم؛ لا ترسل رقم البطاقة كاملاً أو رمز الأمان أو كلمات المرور أو رموز التحقق في المحادثة.',
            ),
            _InfoSectionData(
              en ? 'Retention and your requests' : 'الاحتفاظ بالبيانات وطلباتك',
              en
                  ? 'We retain information for as long as needed to provide the service, maintain records, resolve disputes, and meet legal obligations. You may contact us to ask about or request deletion of your information, subject to applicable retention requirements.'
                  : 'نحتفظ بالمعلومات للمدة اللازمة لتقديم الخدمة وحفظ السجلات وحل النزاعات والوفاء بالالتزامات القانونية. يمكنك التواصل معنا للاستفسار عن بياناتك أو طلب حذفها، مع مراعاة متطلبات الاحتفاظ القانونية.',
            ),
          ],
        );
      case WebsiteInfoType.shipping:
        return _PageContent(
          title: en ? 'Shipping and Delivery Policy' : 'سياسة الشحن والتسليم',
          intro: en
              ? 'Dozza X sells digital products and services only; no physical goods are shipped.'
              : 'تقدم دوزا إكس منتجات وخدمات رقمية فقط، ولا تشحن بضائع مادية.',
          sections: [
            _InfoSectionData(
              en ? 'Digital products' : 'المنتجات الرقمية',
              en
                  ? 'Digital credits are added to the relevant account only after staff verify the package request and receipt. No shipping fee or physical tracking number applies.'
                  : 'يُضاف الرصيد الرقمي إلى الحساب بعد مراجعة طلب الباقة والتحقق من استلام المبلغ بواسطة الإدارة. لا توجد رسوم شحن أو رقم تتبع مادي.',
            ),
            _InfoSectionData(
              en ? 'Custom software services' : 'خدمات البرمجيات المخصصة',
              en
                  ? 'Project files and other agreed deliverables are provided electronically using the delivery method and schedule stated in the applicable quotation or written agreement.'
                  : 'تُسلّم ملفات المشروع والمخرجات المتفق عليها إلكترونيًا بالطريقة والجدول المحددين في عرض السعر أو الاتفاق المكتوب ذي الصلة.',
            ),
            _InfoSectionData(
              en
                  ? 'Payment confirmation or access issue'
                  : 'مشكلة في تأكيد الدفع أو الوصول',
              en
                  ? 'If your package request was verified but credits are missing, contact support@dozzax.com and include the package name and transfer reference.'
                  : 'إذا تمت مراجعة طلب الباقة ولم يظهر الرصيد، تواصل عبر support@dozzax.com مع ذكر اسم الباقة ومرجع التحويل.',
            ),
          ],
        );
      case WebsiteInfoType.checkout:
        return _PageContent(
          title: en ? 'Packages and Support' : 'الباقات والتواصل',
          intro: en
              ? 'Available digital credit packages and their prices are listed below. Choose a package and contact support chat to request it.'
              : 'تظهر أدناه باقات الرصيد الرقمي وأسعارها. اختر باقة ثم تواصل مع الإدارة عبر الشات لطلبها.',
          sections: [
            _InfoSectionData(
              en ? 'How to purchase' : 'طريقة الشراء',
              en
                  ? 'Sign in, open the community page, choose a package, and send the prefilled request through support chat. There is no in-app payment checkout.'
                  : 'سجّل الدخول، وانتقل إلى صفحة المجتمع، واختر باقة ثم أرسل الطلب الجاهز عبر محادثة الدعم. لا يوجد دفع إلكتروني داخل التطبيق.',
            ),
            _InfoSectionData(
              en ? 'Payment and delivery' : 'الدفع والتسليم',
              en
                  ? 'Staff verify each request before manually crediting the account. Package grants are recorded for review. See our Terms, Refund Policy, Privacy Policy, and Shipping Policy for more information.'
                  : 'تراجع الإدارة كل طلب قبل إضافة الرصيد يدوياً، وتُسجل عمليات المنح للمراجعة. راجع الشروط وسياسة الاسترداد والخصوصية والشحن لمزيد من المعلومات.',
            ),
          ],
        );
    }
  }
}

class _PageContent {
  final String title;
  final String intro;
  final List<_InfoSectionData> sections;

  const _PageContent({
    required this.title,
    required this.intro,
    required this.sections,
  });
}

class _InfoSectionData {
  final String title;
  final String body;

  const _InfoSectionData(this.title, this.body);
}

class _InfoSection extends StatelessWidget {
  final String title;
  final String body;

  const _InfoSection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.lexend(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: GoogleFonts.lexend(
                height: 1.65,
                color: AppColors.secondaryText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutPlans extends StatefulWidget {
  const _CheckoutPlans();

  @override
  State<_CheckoutPlans> createState() => _CheckoutPlansState();
}

class _CheckoutPlansState extends State<_CheckoutPlans> {
  late Future<List<JamilaPricingPlan>> _plans;

  @override
  void initState() {
    super.initState();
    _plans = _loadPlans();
  }

  Future<List<JamilaPricingPlan>> _loadPlans() async {
    final response = await Supabase.instance.client
        .from('jamila_pricing_plans')
        .select()
        .eq('is_active', true)
        .order('display_order', ascending: true)
        .order('price_usd', ascending: true);
    return (response as List)
        .map((plan) => JamilaPricingPlan.fromJson(plan))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    return FutureBuilder<List<JamilaPricingPlan>>(
      future: _plans,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Column(
            children: [
              _InfoSection(
                title: isEnglish ? 'Prices unavailable' : 'تعذر تحميل الأسعار',
                body: isEnglish
                    ? 'We could not load current package prices. Please try again.'
                    : 'تعذر تحميل أسعار الباقات الحالية. يرجى إعادة المحاولة.',
              ),
              TextButton(
                onPressed: () => setState(() => _plans = _loadPlans()),
                child: Text(isEnglish ? 'Retry' : 'إعادة المحاولة'),
              ),
            ],
          );
        }
        final plans = snapshot.data ?? const <JamilaPricingPlan>[];
        if (plans.isEmpty) {
          return _InfoSection(
            title: isEnglish ? 'Available packages' : 'الباقات المتاحة',
            body: isEnglish
                ? 'No packages are available right now. Please try again later or contact support.'
                : 'لا توجد باقات متاحة حاليًا. يرجى المحاولة لاحقًا أو التواصل مع الدعم.',
          );
        }
        return Column(
          children: plans
              .map(
                (plan) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      plan.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${plan.pointsAmount.toStringAsFixed(1)} ${isEnglish ? 'credits' : 'جميلة'}',
                    ),
                    trailing: Text(
                      CurrencyAmounts.formatEgp(plan.priceEgp),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _ContactCard extends StatelessWidget {
  final bool isEnglish;

  const _ContactCard({required this.isEnglish});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEnglish ? 'Contact Dozza X' : 'تواصل مع دوزا إكس',
              style: GoogleFonts.lexend(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isEnglish
                  ? 'Giza, Egypt\nEmail: support@dozzax.com\nPhone: +20 127 415 8070'
                  : 'الجيزة، مصر\nالبريد الإلكتروني: support@dozzax.com\nالهاتف: +20 127 415 8070',
              style: GoogleFonts.lexend(
                height: 1.7,
                color: AppColors.secondaryText(context),
              ),
              textDirection: TextDirection.ltr,
              textAlign: isEnglish ? TextAlign.left : TextAlign.right,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
