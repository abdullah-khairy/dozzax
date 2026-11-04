import 'package:dozzax/constructor/communityAppConstructor.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/view/pages/SupportChatPage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class CommunityAdminPage extends StatefulWidget {
  const CommunityAdminPage({super.key});

  @override
  State<CommunityAdminPage> createState() => _CommunityAdminPageState();
}

class _CommunityAdminPageState extends State<CommunityAdminPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  List<CommunityApp> _pendingApps = [];
  List<CommunityApp> _approvedApps = [];
  List<CommunityApp> _rejectedApps = [];
  List<CommunityApp> _completedApps = [];
  List<JamilaPricingPlan> _pricingPlans = [];
  List<CommunitySupportCustomer> _supportCustomers = [];
  bool _loadingSupportCustomers = false;
  String? _supportCustomersError;

  Color _successTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF69D6A5)
      : const Color(0xFF087F5B);

  Color _warningTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFFFC46B)
      : const Color(0xFF8A4B00);

  Color _errorTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFFF8A80)
      : const Color(0xFFB42318);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    final pending = await CommunityApp.fetchAdminApps('pending');
    final approved = await CommunityApp.fetchAdminApps('approved');
    final rejected = await CommunityApp.fetchAdminApps('rejected');
    final completed = await CommunityApp.fetchAdminApps('completed');
    final plans = await JamilaPricingPlan.fetchAllPlansAdmin();
    await _loadSupportCustomers();

    if (mounted) {
      setState(() {
        _pendingApps = pending;
        _approvedApps = approved;
        _rejectedApps = rejected;
        _completedApps = completed;
        _pricingPlans = plans;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadSupportCustomers() async {
    if (mounted) {
      setState(() {
        _loadingSupportCustomers = true;
        _supportCustomersError = null;
      });
    }
    try {
      final customers = await CommunitySupportCustomer.fetchAdminCustomers();
      if (mounted) {
        setState(() {
          _supportCustomers = customers;
          _loadingSupportCustomers = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _supportCustomersError = error.toString();
          _loadingSupportCustomers = false;
        });
      }
    }
  }

  Future<void> _handleReview(CommunityApp app, bool approve) async {
    String rejectionReason = '';
    if (!approve) {
      final reasonCtrl = TextEditingController();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'سبب رفض البرنامج',
            style: GoogleFonts.lexend(
              color: AppColors.text(ctx),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: reasonCtrl,
            maxLines: 3,
            style: TextStyle(color: AppColors.text(ctx)),
            decoration: InputDecoration(
              hintText: 'اكتب سبب الرفض لصاحب البرنامج...',
              hintStyle: TextStyle(color: AppColors.secondaryText(ctx)),
              filled: true,
              fillColor: Theme.of(ctx).inputDecorationTheme.fillColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'إلغاء',
                style: TextStyle(color: AppColors.secondaryText(ctx)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB42318),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'تأكيد الرفض',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      rejectionReason = reasonCtrl.text.trim();
    }

    final res = await CommunityApp.adminReview(
      appId: app.id!,
      approve: approve,
      rejectionReason: rejectionReason,
    );

    if (mounted) {
      if (res['success'] == true) {
        _showSnack(
          approve
              ? '✅ تمت الموافقة على البرنامج بنجاح ونُشر للمستخدمين'
              : 'تم رفض البرنامج وإشعار صاحبه',
          isError: !approve,
        );
        _loadAll();
      } else {
        _showSnack(res['message'] ?? 'فشلت العملية', isError: true);
      }
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.lexend()),
        backgroundColor: isError
            ? const Color(0xFFB42318)
            : const Color(0xFF087F5B),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        title: Text(
          'إدارة برامج المجتمع',
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.lightText,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: _loadAll,
            tooltip: 'تحديث',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.secondaryText(context),
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            _buildTab(
              'بانتظار المراجعة',
              _pendingApps.length,
              _warningTextColor(context),
            ),
            _buildTab(
              'المعتمدة والنشطة',
              _approvedApps.length,
              _successTextColor(context),
            ),
            _buildTab(
              'المرفوضة',
              _rejectedApps.length,
              _errorTextColor(context),
            ),
            _buildTab(
              'المكتملة والـ 15 يوم',
              _completedApps.length,
              Theme.of(context).colorScheme.primary,
            ),
            _buildTab(
              'الباقات',
              _pricingPlans.length,
              Theme.of(context).colorScheme.secondary,
            ),
            _buildTab(
              'عملاء الشات',
              _supportCustomers.length,
              Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAppsList(_pendingApps, isPending: true),
                _buildAppsList(_approvedApps),
                _buildAppsList(_rejectedApps, isRejected: true),
                _buildCompletedList(_completedApps),
                _buildPricingAndSupportTab(),
                _buildSupportCustomersTab(),
              ],
            ),
    );
  }

  Tab _buildTab(String label, int count, Color color) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppsList(
    List<CommunityApp> list, {
    bool isPending = false,
    bool isRejected = false,
  }) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          'لا توجد برامج في هذا القسم',
          style: GoogleFonts.lexend(
            color: AppColors.secondaryText(context),
            fontSize: 15,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      itemBuilder: (ctx, i) {
        final app = list[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Theme.of(ctx).dividerColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.15,
                      ),
                      child: const Icon(
                        Icons.android,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.appName,
                            style: GoogleFonts.lexend(
                              color: AppColors.text(ctx),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'المبرمج: ${app.ownerName}',
                            style: GoogleFonts.lexend(
                              color: AppColors.secondaryText(ctx),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isPending)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _warningTextColor(ctx)),
                        ),
                        child: Text(
                          'قيد الانتظار',
                          style: TextStyle(
                            color: _warningTextColor(ctx),
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  app.description,
                  style: GoogleFonts.lexend(
                    color: AppColors.secondaryText(ctx),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: [
                    if (app.playStoreUrl.isNotEmpty)
                      ActionChip(
                        avatar: Icon(
                          Icons.shop,
                          size: 16,
                          color: _successTextColor(ctx),
                        ),
                        label: Text(
                          'Google Play',
                          style: TextStyle(color: _successTextColor(ctx)),
                        ),
                        backgroundColor: Colors.green.withValues(alpha: 0.1),
                        onPressed: () => _launchUrl(app.playStoreUrl),
                      ),
                    if (app.testUrl.isNotEmpty)
                      ActionChip(
                        avatar: Icon(
                          Icons.open_in_new,
                          size: 16,
                          color: Theme.of(ctx).colorScheme.primary,
                        ),
                        label: Text(
                          'رابط التجربة',
                          style: TextStyle(
                            color: Theme.of(ctx).colorScheme.primary,
                          ),
                        ),
                        backgroundColor: Theme.of(
                          ctx,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        onPressed: () => _launchUrl(app.testUrl),
                      ),
                  ],
                ),
                if (isRejected && app.rejectionReason != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _errorTextColor(ctx).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _errorTextColor(ctx).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'سبب الرفض: ${app.rejectionReason}',
                      style: GoogleFonts.lexend(
                        color: _errorTextColor(ctx),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                if (isPending) ...[
                  Divider(color: Theme.of(ctx).dividerColor, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _errorTextColor(ctx),
                        ),
                        onPressed: () => _handleReview(app, false),
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('رفض'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF087F5B),
                        ),
                        onPressed: () => _handleReview(app, true),
                        icon: const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'قبول ونشر',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompletedList(List<CommunityApp> list) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          'لا توجد برامج بدأت مرحلة الـ 15 يوماً بعد',
          style: GoogleFonts.lexend(
            color: AppColors.secondaryText(context),
            fontSize: 15,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      itemBuilder: (ctx, i) {
        final app = list[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Theme.of(ctx).dividerColor),
          ),
          child: ExpansionTile(
            title: Text(
              app.appName,
              style: GoogleFonts.lexend(
                color: AppColors.text(ctx),
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              'المقبولين: ${app.acceptedMembersCount}/15 | الحالة: ${app.isBatchStarted ? "مرحلة الـ 15 يوماً نشطة 🚀" : "بانتظار اكتمال 15 مستخدم"}',
              style: GoogleFonts.lexend(
                color: AppColors.secondaryText(ctx),
                fontSize: 12,
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: FutureBuilder<List<AppMember>>(
                  future: AppMember.fetchAcceptedForApp(app.id!),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final members = snapshot.data ?? [];
                    if (members.isEmpty) {
                      return Text(
                        'لا يوجد مستخدمين مقبولين حتى الآن',
                        style: TextStyle(
                          color: AppColors.secondaryText(context),
                        ),
                      );
                    }
                    return Column(
                      children: members.map((m) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkBg
                                : AppColors.lightSecondary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.primary.withValues(
                                  alpha: 0.2,
                                ),
                                child: Text(
                                  '${m.daysCompleted}',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.memberName,
                                      style: TextStyle(
                                        color: AppColors.text(context),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'الأيام: ${m.daysCompleted}/15 | الحالة: ${m.status}',
                                      style: TextStyle(
                                        color: AppColors.secondaryText(context),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (m.daysCompleted >= 15 && !m.pointAwarded)
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF087F5B),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed: () async {
                                    final res = await AppMember.awardPoint(
                                      m.id!,
                                    );
                                    if (mounted) {
                                      _showSnack(
                                        res['message'] ?? '',
                                        isError: res['success'] != true,
                                      );
                                      setState(() {});
                                    }
                                  },
                                  child: const Text(
                                    'منح الجميلة ⭐',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                )
                              else if (m.pointAwarded)
                                Text(
                                  'تمت المكافأة ✅',
                                  style: TextStyle(
                                    color: _successTextColor(context),
                                    fontSize: 12,
                                  ),
                                )
                              else
                                Text(
                                  '${m.remainingDays} يوم متبقي',
                                  style: TextStyle(
                                    color: _warningTextColor(context),
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── تاب 5: تسعير الباقات ───────────────────────────────────────────
  Widget _buildPricingAndSupportTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // لا يوجد دفع إلكتروني؛ تتم مراجعة طلب الباقة يدوياً عبر الدعم.
          Card(
            color: AppColors.surface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.support_agent,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'طلب الباقات ومراجعة الرصيد',
                              style: GoogleFonts.lexend(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.text(context),
                              ),
                            ),
                            Text(
                              'لا توجد بوابة دفع داخل التطبيق. منح الرصيد يتم يدوياً من تبويب عملاء الشات.',
                              style: TextStyle(
                                color: AppColors.secondaryText(context),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'يختار المستخدم الباقة ويتواصل مع الدعم لمعرفة السعر وإتمام الطلب خارج التطبيق. بعد التحقق من التحصيل، اختر الباقة من تبويب عملاء الشات لمنحها. كل عملية تُسجّل في سجل الإدارة والمعاملات، ويجب كتابة سبب واضح. لا تمنح رصيداً بناءً على صورة إيصال فقط؛ تحقق من وصول المبلغ لحساب الشركة.',
                      style: TextStyle(
                        color: AppColors.secondaryText(context),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // كرت باقات تسعير الجميلات
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'باقات تسعير الجميلات (${_pricingPlans.length})',
                    style: GoogleFonts.lexend(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: AppColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'حدد أسعار الجميلات التي يشتريها أصحاب البرامج لدفعها للمختبرين',
                    style: TextStyle(
                      color: AppColors.secondaryText(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text(
                  'إضافة باقة جديدة',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () => _showAddEditPlanDialog(null),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (_pricingPlans.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Text(
                  'لا توجد باقات تسعير حالياً. أضف باقة جديدة للبدء.',
                  style: GoogleFonts.lexend(
                    color: AppColors.secondaryText(context),
                  ),
                ),
              ),
            )
          else
            ..._pricingPlans.map(_buildAdminPlanCard),
        ],
      ),
    );
  }

  Widget _buildSupportCustomersTab() {
    if (_loadingSupportCustomers) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_supportCustomersError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تعذر تحميل عملاء الدعم: $_supportCustomersError',
                textAlign: TextAlign.center,
                style: TextStyle(color: _errorTextColor(context)),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadSupportCustomers,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSupportCustomers,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppColors.surface(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'طلبات الباقات من محادثات الدعم',
                    style: GoogleFonts.lexend(
                      color: AppColors.text(context),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'تحقق من وصول المبلغ فعلياً قبل منح الباقة. كل منح أو إيقاف يُسجل باسم المسؤول والسبب في سجل تدقيق لا يمكن للمستخدم تعديله.',
                    style: TextStyle(
                      color: AppColors.secondaryText(context),
                      height: 1.45,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: _showCommunityAuditLog,
                      icon: const Icon(Icons.history),
                      label: const Text('سجل إجراءات الإدارة'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_supportCustomers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(36),
              child: Center(
                child: Text(
                  'لا توجد محادثات دعم مسجلة حتى الآن.',
                  style: TextStyle(color: AppColors.secondaryText(context)),
                ),
              ),
            )
          else
            ..._supportCustomers.map(_buildSupportCustomerCard),
        ],
      ),
    );
  }

  Widget _buildSupportCustomerCard(CommunitySupportCustomer customer) {
    final title = customer.name.trim().isEmpty ? 'مستخدم' : customer.name;
    return Card(
      color: AppColors.surface(context),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: customer.isSuspended
                      ? _errorTextColor(context).withValues(alpha: 0.15)
                      : AppColors.primary.withValues(alpha: 0.15),
                  child: Icon(
                    customer.isSuspended
                        ? Icons.person_off_outlined
                        : Icons.person_outline,
                    color: customer.isSuspended
                        ? _errorTextColor(context)
                        : AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        customer.email.isEmpty ? customer.uid : customer.email,
                        style: TextStyle(
                          color: AppColors.secondaryText(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (customer.isSuspended)
                  Chip(
                    label: const Text('موقوف'),
                    labelStyle: TextStyle(
                      color: _errorTextColor(context),
                      fontSize: 11,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _customerBalance('المتاح', customer.availablePoints),
                _customerBalance('المحجوز', customer.reservedPoints),
                _customerBalance('المكتسب', customer.totalEarned),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SupportChatPage(initialCustomerUid: customer.uid),
                    ),
                  ),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('فتح المحادثة'),
                ),
                ElevatedButton.icon(
                  onPressed: customer.isSuspended
                      ? null
                      : () => _showGrantPlanDialog(customer),
                  icon: const Icon(Icons.add_card),
                  label: const Text('منح باقة'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showAccountSuspensionDialog(
                    customer,
                    suspend: !customer.isSuspended,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: customer.isSuspended
                        ? _successTextColor(context)
                        : _errorTextColor(context),
                  ),
                  icon: Icon(
                    customer.isSuspended
                        ? Icons.lock_open_outlined
                        : Icons.block_outlined,
                  ),
                  label: Text(
                    customer.isSuspended ? 'إعادة التفعيل' : 'إيقاف الحساب',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _customerBalance(String label, double amount) {
    return Text(
      '$label: ${amount.toStringAsFixed(1)} جميلة',
      style: TextStyle(color: AppColors.secondaryText(context), fontSize: 12),
    );
  }

  Future<void> _showGrantPlanDialog(CommunitySupportCustomer customer) async {
    final activePlans = _pricingPlans.where((plan) => plan.isActive).toList();
    if (activePlans.isEmpty) {
      _showSnack('لا توجد باقات نشطة لمنحها.', isError: true);
      return;
    }

    final reasonController = TextEditingController();
    JamilaPricingPlan? selectedPlan = activePlans.firstWhere(
      (plan) => plan.isPopular,
      orElse: () => activePlans.first,
    );
    var saving = false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface(dialogContext),
          title: Text(
            'منح باقة لـ ${customer.name.isEmpty ? customer.uid : customer.name}',
            style: TextStyle(color: AppColors.text(dialogContext)),
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<JamilaPricingPlan>(
                  initialValue: selectedPlan,
                  decoration: const InputDecoration(labelText: 'الباقة'),
                  items: activePlans
                      .map(
                        (plan) => DropdownMenuItem(
                          value: plan,
                          child: Text(
                            '${plan.title} — ${plan.pointsAmount.toStringAsFixed(0)} جميلة',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: saving
                      ? null
                      : (plan) => setDialogState(() => selectedPlan = plan),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  maxLength: 300,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'سبب المنح / مرجع التحصيل',
                    hintText: 'مثال: تم التحقق من التحويل البنكي رقم ...',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: saving || selectedPlan == null
                  ? null
                  : () async {
                      final reason = reasonController.text.trim();
                      if (reason.length < 3) {
                        _showSnack(
                          'اكتب سبباً واضحاً قبل منح الباقة.',
                          isError: true,
                        );
                        return;
                      }
                      setDialogState(() => saving = true);
                      try {
                        final response =
                            await CommunitySupportCustomer.grantPlanAdmin(
                              customerUid: customer.uid,
                              planId: selectedPlan!.id,
                              reason: reason,
                            );
                        if (response['success'] != true) {
                          throw StateError(
                            response['message']?.toString() ??
                                'تعذر منح الباقة.',
                          );
                        }
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (error) {
                        if (dialogContext.mounted) {
                          setDialogState(() => saving = false);
                        }
                        _showSnack(
                          error.toString().replaceFirst('Bad state: ', ''),
                          isError: true,
                        );
                        await _loadSupportCustomers();
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('تأكيد المنح'),
            ),
          ],
        ),
      ),
    );
    reasonController.dispose();
    if (result == true) {
      await _loadSupportCustomers();
      _showSnack('تم تسجيل منح الباقة وإضافة الجميلات.');
    }
  }

  Future<void> _showAccountSuspensionDialog(
    CommunitySupportCustomer customer, {
    required bool suspend,
  }) async {
    final reasonController = TextEditingController();
    var saving = false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface(dialogContext),
          title: Text(
            suspend ? 'إيقاف الحساب' : 'إعادة تفعيل الحساب',
            style: TextStyle(color: AppColors.text(dialogContext)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                suspend
                    ? 'سيُمنع الحساب من تسجيل الدخول واستخدام عمليات المجتمع حتى يراجعه مسؤول.'
                    : 'سيُسمح للحساب بتسجيل الدخول واستخدام الخدمة مجدداً.',
                style: TextStyle(color: AppColors.secondaryText(dialogContext)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLength: 300,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'سبب الإجراء (مطلوب)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: suspend
                  ? FilledButton.styleFrom(
                      backgroundColor: _errorTextColor(dialogContext),
                    )
                  : null,
              onPressed: saving
                  ? null
                  : () async {
                      final reason = reasonController.text.trim();
                      if (reason.length < 3) {
                        _showSnack(
                          'اكتب سبباً واضحاً قبل تنفيذ الإجراء.',
                          isError: true,
                        );
                        return;
                      }
                      setDialogState(() => saving = true);
                      try {
                        final response =
                            await CommunitySupportCustomer.setSuspendedAdmin(
                              customerUid: customer.uid,
                              isSuspended: suspend,
                              reason: reason,
                            );
                        if (response['success'] != true) {
                          throw StateError(
                            response['message']?.toString() ??
                                'تعذر تغيير حالة الحساب.',
                          );
                        }
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (error) {
                        if (dialogContext.mounted) {
                          setDialogState(() => saving = false);
                        }
                        _showSnack(
                          error.toString().replaceFirst('Bad state: ', ''),
                          isError: true,
                        );
                        await _loadSupportCustomers();
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(suspend ? 'إيقاف الحساب' : 'إعادة التفعيل'),
            ),
          ],
        ),
      ),
    );
    reasonController.dispose();
    if (result == true) {
      await _loadSupportCustomers();
      _showSnack(
        suspend ? 'تم إيقاف الحساب وتسجيل السبب.' : 'تمت إعادة تفعيل الحساب.',
      );
    }
  }

  Future<void> _showCommunityAuditLog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface(dialogContext),
        title: Text(
          'سجل إجراءات الإدارة',
          style: TextStyle(color: AppColors.text(dialogContext)),
        ),
        content: SizedBox(
          width: 600,
          height: 480,
          child: FutureBuilder<List<CommunityAdminAuditEvent>>(
            future: CommunityAdminAuditEvent.fetchAdminEvents(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'تعذر تحميل السجل: ${snapshot.error}',
                    style: TextStyle(color: _errorTextColor(context)),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final events = snapshot.data!;
              if (events.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد إجراءات مسجلة.',
                    style: TextStyle(color: AppColors.secondaryText(context)),
                  ),
                );
              }
              return ListView.separated(
                itemCount: events.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final event = events[index];
                  final action = switch (event.action) {
                    'grant_plan' =>
                      'منح باقة (${event.pointsAmount ?? 0} جميلة)',
                    'suspend' => 'إيقاف الحساب',
                    'reactivate' => 'إعادة تفعيل الحساب',
                    _ => event.action,
                  };
                  return ListTile(
                    dense: true,
                    title: Text(
                      action,
                      style: TextStyle(color: AppColors.text(context)),
                    ),
                    subtitle: Text(
                      'العميل: ${event.customerUid}\nالمسؤول: ${event.adminUid}\nالسبب: ${event.reason}',
                      style: TextStyle(
                        color: AppColors.secondaryText(context),
                        fontSize: 11,
                      ),
                    ),
                    trailing: Text(
                      event.createdAt?.toLocal().toString().split('.').first ??
                          '',
                      style: TextStyle(
                        color: AppColors.secondaryText(context),
                        fontSize: 10,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminPlanCard(JamilaPricingPlan plan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: AppColors.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: plan.isActive
              ? Theme.of(context).dividerColor
              : _errorTextColor(context).withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            // رمز الباقة
            CircleAvatar(
              radius: 24,
              backgroundColor: plan.isPopular
                  ? Colors.amber.withValues(alpha: 0.2)
                  : AppColors.primary.withValues(alpha: 0.15),
              child: Icon(
                plan.isPopular ? Icons.star_rounded : Icons.loyalty_rounded,
                color: plan.isPopular ? Colors.amber : AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),

            // التفاصيل
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        plan.title,
                        style: GoogleFonts.lexend(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.text(context),
                        ),
                      ),
                      if (plan.badgeText.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _warningTextColor(context),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            plan.badgeText,
                            style: TextStyle(
                              fontSize: 10,
                              color: _warningTextColor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      if (!plan.isActive) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'معطلة',
                            style: TextStyle(
                              fontSize: 10,
                              color: _errorTextColor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (plan.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      plan.description,
                      style: TextStyle(
                        color: AppColors.secondaryText(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'السعر: \$${plan.priceUsd.toStringAsFixed(2)} USD',
                          style: TextStyle(
                            color: _successTextColor(context),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'الجميلات: ${plan.pointsAmount.toStringAsFixed(0)} جميلة ⭐',
                          style: TextStyle(
                            color: _warningTextColor(context),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '(معدل: \$${plan.pricePerPoint.toStringAsFixed(2)} / جميلة)',
                        style: TextStyle(
                          color: AppColors.secondaryText(context),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // أزرار التحكم
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                  tooltip: 'تعديل الباقة',
                  onPressed: () => _showAddEditPlanDialog(plan),
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: _errorTextColor(context),
                  ),
                  tooltip: 'حذف الباقة',
                  onPressed: () => _confirmDeletePlan(plan),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeletePlan(JamilaPricingPlan plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'حذف الباقة (${plan.title})',
          style: GoogleFonts.lexend(
            color: AppColors.text(ctx),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'هل أنت متأكد من حذف هذه الباقة نهائياً من قائمة الشراء؟',
          style: TextStyle(color: AppColors.secondaryText(ctx)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'إلغاء',
              style: TextStyle(color: AppColors.secondaryText(ctx)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB42318),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'تأكيد الحذف',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final res = await JamilaPricingPlan.deletePlanAdmin(plan.id);
      if (mounted) {
        _showSnack(
          res['success'] == true ? 'تم حذف الباقة بنجاح' : 'فشل حذف الباقة',
          isError: res['success'] != true,
        );
        _loadAll();
      }
    }
  }

  void _showAddEditPlanDialog(JamilaPricingPlan? existingPlan) {
    final isEdit = existingPlan != null;
    final titleCtrl = TextEditingController(text: existingPlan?.title ?? '');
    final descCtrl = TextEditingController(
      text: existingPlan?.description ?? '',
    );
    final priceCtrl = TextEditingController(
      text: existingPlan != null
          ? existingPlan.priceUsd.toStringAsFixed(2)
          : '',
    );
    final pointsCtrl = TextEditingController(
      text: existingPlan != null
          ? existingPlan.pointsAmount.toStringAsFixed(0)
          : '',
    );
    final badgeCtrl = TextEditingController(
      text: existingPlan?.badgeText ?? '',
    );
    final orderCtrl = TextEditingController(
      text: (existingPlan?.displayOrder ?? _pricingPlans.length + 1).toString(),
    );

    bool isPopular = existingPlan?.isPopular ?? false;
    bool isActive = existingPlan?.isActive ?? true;
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            isEdit ? 'تعديل باقة تسعير الجميلات' : 'إضافة باقة تسعير جديدة',
            style: GoogleFonts.lexend(
              fontWeight: FontWeight.bold,
              color: AppColors.text(ctx),
              fontSize: 16,
            ),
          ),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleCtrl,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'اسم الباقة مطلوب'
                          : null,
                      style: TextStyle(
                        color: AppColors.text(ctx),
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        labelText: 'اسم الباقة (مثلاً: باقة المطورين 15 مختبر)',
                        filled: true,
                        fillColor: Theme.of(ctx).inputDecorationTheme.fillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      style: TextStyle(
                        color: AppColors.text(ctx),
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        labelText: 'وصف الباقة (توضيح لما تغطيه للمشتري)',
                        filled: true,
                        fillColor: Theme.of(ctx).inputDecorationTheme.fillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (v) =>
                                v == null || double.tryParse(v) == null
                                ? 'أدخل سعراً صالحاً'
                                : null,
                            style: TextStyle(
                              color: AppColors.text(ctx),
                              fontSize: 13,
                            ),
                            decoration: InputDecoration(
                              labelText: 'السعر بالدولار (\$ USD)',
                              prefixIcon: Icon(
                                Icons.attach_money,
                                color: _successTextColor(ctx),
                              ),
                              filled: true,
                              fillColor: Theme.of(
                                ctx,
                              ).inputDecorationTheme.fillColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: pointsCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (v) =>
                                v == null || double.tryParse(v) == null
                                ? 'أدخل عدد الجميلات'
                                : null,
                            style: TextStyle(
                              color: AppColors.text(ctx),
                              fontSize: 13,
                            ),
                            decoration: InputDecoration(
                              labelText: 'عدد الجميلات الممنوحة',
                              prefixIcon: Icon(
                                Icons.stars,
                                color: _warningTextColor(ctx),
                              ),
                              filled: true,
                              fillColor: Theme.of(
                                ctx,
                              ).inputDecorationTheme.fillColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: badgeCtrl,
                            style: TextStyle(
                              color: AppColors.text(ctx),
                              fontSize: 13,
                            ),
                            decoration: InputDecoration(
                              labelText: 'شارة تمييز (اختياري: الأكثر طلباً ⭐)',
                              filled: true,
                              fillColor: Theme.of(
                                ctx,
                              ).inputDecorationTheme.fillColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: orderCtrl,
                            keyboardType: TextInputType.number,
                            style: TextStyle(
                              color: AppColors.text(ctx),
                              fontSize: 13,
                            ),
                            decoration: InputDecoration(
                              labelText: 'ترتيب الظهور',
                              filled: true,
                              fillColor: Theme.of(
                                ctx,
                              ).inputDecorationTheme.fillColor,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'باقة مميزة / الأكثر طلباً ⭐',
                        style: TextStyle(
                          color: AppColors.text(ctx),
                          fontSize: 13,
                        ),
                      ),
                      value: isPopular,
                      activeThumbColor: _warningTextColor(ctx),
                      onChanged: (v) => setDlg(() => isPopular = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'الباقة مفعلة ومتاحة للشراء',
                        style: TextStyle(
                          color: AppColors.text(ctx),
                          fontSize: 13,
                        ),
                      ),
                      value: isActive,
                      activeThumbColor: _successTextColor(ctx),
                      onChanged: (v) => setDlg(() => isActive = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: Text(
                'إلغاء',
                style: TextStyle(color: AppColors.secondaryText(ctx)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDlg(() => isSaving = true);

                      final res = await JamilaPricingPlan.savePlanAdmin(
                        id: existingPlan?.id,
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        priceUsd: double.parse(priceCtrl.text.trim()),
                        pointsAmount: double.parse(pointsCtrl.text.trim()),
                        badgeText: badgeCtrl.text.trim(),
                        isPopular: isPopular,
                        isActive: isActive,
                        displayOrder: int.tryParse(orderCtrl.text.trim()) ?? 0,
                      );

                      setDlg(() => isSaving = false);
                      if (ctx.mounted) Navigator.pop(ctx);

                      if (res['success'] == true) {
                        _showSnack(
                          isEdit
                              ? '✅ تم تعديل الباقة بنجاح'
                              : '✅ تم إضافة باقة التسعير بنجاح',
                          isError: false,
                        );
                        _loadAll();
                      } else {
                        _showSnack(res['message'] ?? 'فشلت العملية');
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      isEdit ? 'تحديث الباقة' : 'حفظ الباقة',
                      style: const TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
