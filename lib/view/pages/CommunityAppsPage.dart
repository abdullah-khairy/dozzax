import 'package:dozzax/constructor/communityAppConstructor.dart';
import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:dozzax/l10n/string_extensions.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/view/admin/CommunityAdminPage.dart';
import 'package:dozzax/view/widgets/jamila_support_dialog.dart';
import 'package:dozzax/view/pages/SupportChatPage.dart';
import 'package:dozzax/models/app_usage_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CommunityAppsPage extends StatefulWidget {
  const CommunityAppsPage({super.key});

  @override
  State<CommunityAppsPage> createState() => _CommunityAppsPageState();
}

class _CommunityAppsPageState extends State<CommunityAppsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;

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

  Color _feedbackColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFD0BCFF)
      : const Color(0xFF6941C6);

  Color _infoTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF90CAF9)
      : const Color(0xFF155EEF);

  String? _currentUid;
  String _currentUserName = '';
  bool _isAdmin = false;
  bool _isLoggedIn = false;

  UserWallet? _wallet;
  List<AppNotification> _notifications = [];

  List<CommunityApp> _publicApps = [];
  bool _loadingPublic = true;

  List<CommunityApp> _myApps = [];
  bool _loadingMyApps = true;

  List<AppMember> _joinedApps = [];
  bool _loadingJoined = true;

  List<JoinRequest> _incomingRequests = [];
  bool _loadingRequests = true;

  final Map<int, String?> _myRequestStatus = {};
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final user = Supabase.instance.client.auth.currentUser;
    _currentUid = user?.id;
    _isLoggedIn = _currentUid != null;

    if (_isLoggedIn) {
      try {
        final profile = await ProgrammerConstractor().getProfileData(null);
        if (profile != null) {
          _currentUserName = profile.name;
          _isAdmin = profile.admin;
        }
      } catch (_) {}
    }

    await Future.wait([_loadPublicApps(), if (_isLoggedIn) _loadUserData()]);
    if (_isLoggedIn) {
      await _showCommunityGuideForFirstVisit();
    }
  }

  Future<void> _showCommunityGuideForFirstVisit() async {
    final preferences = await SharedPreferences.getInstance();
    final seenKey = 'community_guide_seen_$_currentUid';
    if (preferences.getBool(seenKey) == true || !mounted) return;

    await preferences.setBool(seenKey, true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showCommunityGuide();
    });
  }

  void _showCommunityGuide() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface(dialogContext),
        title: Row(
          children: [
            const Icon(Icons.groups_rounded, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'كيف يعمل مجتمع DozzaX؟'.tr(dialogContext),
                style: TextStyle(
                  color: AppColors.text(dialogContext),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGuideStep(
                  dialogContext,
                  Icons.rocket_launch_outlined,
                  'عندك برنامج وتحتاج مستخدمين؟'.tr(dialogContext),
                  'أضف برنامجك من زر «أضف برنامجك»، وبعد اعتماده سيظهر في قسم «استكشاف البرامج المتاحة».'
                      .tr(dialogContext),
                ),
                _buildGuideStep(
                  dialogContext,
                  Icons.stars_rounded,
                  'تريد تجربة برامج الآخرين؟'.tr(dialogContext),
                  'قدّم طلب انضمام من قسم الاستكشاف. بعد قبولك، استخدم البرنامج وسجّل نشاطك يوميًا لمدة 15 يومًا متواصلًا.'
                      .tr(dialogContext),
                ),
                _buildGuideStep(
                  dialogContext,
                  Icons.account_balance_wallet_outlined,
                  'كيف تكسب الجميلات وتستخدمها؟'.tr(dialogContext),
                  'بعد إكمال الاختبار والتحقق منه واعتماد منح المكافأة، تُضاف جميلة إلى رصيدك المتاح. استخدمها لحجز مختبرين لبرنامجك.'
                      .tr(dialogContext),
                ),
                _buildGuideStep(
                  dialogContext,
                  Icons.info_outline_rounded,
                  'هل يمكن سحب الجميلات كأموال؟'.tr(dialogContext),
                  'نعم، يتم العمل علي ذالك، السحب النقدي غير متاح حاليًا. يمكنك التواصل مع الإدارة لطلب السحب.'
                      .tr(dialogContext),
                ),
                const SizedBox(height: 8),
                Text(
                  'استكشف البرامج المتاحة، برامجي، انضممت إليها، وطلبات الانضمام لبرامجي من الأقسام بالأعلى.'
                      .tr(dialogContext),
                  style: TextStyle(
                    color: AppColors.secondaryText(dialogContext),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('فهمت'.tr(dialogContext)),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideStep(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.secondaryText(context),
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadUserData() async {
    if (!_isLoggedIn) return;
    await Future.wait([
      _loadWallet(),
      _loadNotifications(),
      _loadMyApps(),
      _loadJoinedApps(),
      _loadIncomingRequests(),
    ]);
  }

  Future<void> _loadWallet() async {
    final w = await UserWallet.fetchMyWallet();
    if (mounted) setState(() => _wallet = w);
  }

  Future<void> _loadNotifications() async {
    final n = await AppNotification.fetchMyNotifications();
    if (mounted) setState(() => _notifications = n);
  }

  Future<void> _loadPublicApps() async {
    setState(() => _loadingPublic = true);
    final apps = await CommunityApp.fetchPublicApproved();

    if (_isLoggedIn && _currentUid != null) {
      final myReqs = await JoinRequest.fetchMyRequests(_currentUid!);
      final myMembers = await AppMember.fetchMyJoinedApps(_currentUid!);

      final reqMap = {for (var r in myReqs) r.appId: r.status};
      final memberMap = {for (var m in myMembers) m.appId: m.status};

      for (final app in apps) {
        if (app.id == null) continue;
        if (memberMap.containsKey(app.id)) {
          _myRequestStatus[app.id!] = 'member';
        } else {
          _myRequestStatus[app.id!] = reqMap[app.id];
        }
      }
    }

    if (mounted) {
      setState(() {
        _publicApps = apps;
        _loadingPublic = false;
      });
    }
  }

  Future<void> _loadMyApps() async {
    if (!_isLoggedIn) return;
    setState(() => _loadingMyApps = true);
    final apps = await CommunityApp.fetchMyApps(_currentUid!);
    if (mounted) {
      setState(() {
        _myApps = apps;
        _loadingMyApps = false;
      });
    }
  }

  Future<void> _loadJoinedApps() async {
    if (!_isLoggedIn) return;
    setState(() => _loadingJoined = true);
    final list = await AppMember.fetchMyJoinedApps(_currentUid!);
    if (mounted) {
      setState(() {
        _joinedApps = list;
        _loadingJoined = false;
      });
    }
  }

  Future<void> _loadIncomingRequests() async {
    if (!_isLoggedIn) return;
    setState(() => _loadingRequests = true);
    final reqs = await JoinRequest.fetchIncoming(_currentUid!);
    if (mounted) {
      setState(() {
        _incomingRequests = reqs;
        _loadingRequests = false;
      });
    }
  }

  Future<void> _refreshAll() async {
    await Future.wait([_loadPublicApps(), if (_isLoggedIn) _loadUserData()]);
  }

  void _showNotificationsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.notifications_active, color: AppColors.primary),
            const SizedBox(width: 10),
            Text(
              'سجل الإشعارات'.tr(ctx),
              style: GoogleFonts.lexend(
                color: AppColors.text(ctx),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 450,
          height: 400,
          child: _notifications.isEmpty
              ? Center(
                  child: Text(
                    'لا توجد إشعارات حالياً'.tr(ctx),
                    style: TextStyle(color: AppColors.secondaryText(ctx)),
                  ),
                )
              : ListView.builder(
                  itemCount: _notifications.length,
                  itemBuilder: (c, i) {
                    final item = _notifications[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: item.isRead
                            ? (Theme.of(c).brightness == Brightness.dark
                                  ? AppColors.darkSurface
                                  : AppColors.lightSecondary)
                            : AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: item.isRead
                              ? Theme.of(c).dividerColor
                              : AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: TextStyle(
                                    color: AppColors.text(c),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              if (!item.isRead)
                                IconButton(
                                  icon: const Icon(
                                    Icons.done,
                                    color: AppColors.primary,
                                    size: 16,
                                  ),
                                  onPressed: () async {
                                    await AppNotification.markAsRead(item.id);
                                    _loadNotifications();
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.message,
                            style: TextStyle(
                              color: AppColors.secondaryText(c),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إغلاق'.tr(ctx),
              style: TextStyle(color: AppColors.secondaryText(ctx)),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddAppDialog(BuildContext context, bool isDark) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final playCtrl = TextEditingController();
    final testCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool saving = false;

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
            'إضافة برنامج جديد للمراجعة'.tr(ctx),
            style: GoogleFonts.lexend(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: AppColors.text(ctx),
            ),
          ),
          content: SizedBox(
            width: 500,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'تنبيه أمني: بمجرد إضافة البرنامج ومراجعته من الآدمن، لن تتمكن من تعديل بياناته لضمان مصداقية الرابط والمواصفات للمستخدمين.'
                                  .tr(ctx),
                              style: GoogleFonts.lexend(
                                color: AppColors.warning,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextFormField(
                      controller: nameCtrl,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'الاسم مطلوب'.tr(ctx)
                          : null,
                      style: GoogleFonts.lexend(
                        color: isDark ? Colors.white : AppColors.lightText,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        labelText: 'اسم البرنامج'.tr(ctx),
                        prefixIcon: const Icon(
                          Icons.apps,
                          color: AppColors.primary,
                        ),
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : AppColors.lightSecondary,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 3,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'الوصف مطلوب'.tr(ctx)
                          : null,
                      style: GoogleFonts.lexend(
                        color: isDark ? Colors.white : AppColors.lightText,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        labelText: 'وصف ومواصفات البرنامج'.tr(ctx),
                        prefixIcon: const Icon(
                          Icons.description,
                          color: AppColors.primary,
                        ),
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : AppColors.lightSecondary,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: playCtrl,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'رابط Google Play مطلوب'.tr(ctx)
                          : null,
                      style: GoogleFonts.lexend(
                        color: isDark ? Colors.white : AppColors.lightText,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        labelText: 'رابط Google Play'.tr(ctx),
                        hintText: 'https://play.google.com/...',
                        prefixIcon: const Icon(Icons.shop, color: Colors.green),
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : AppColors.lightSecondary,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: testCtrl,
                      style: GoogleFonts.lexend(
                        color: isDark ? Colors.white : AppColors.lightText,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        labelText: 'رابط التجربة (اختياري)'.tr(ctx),
                        hintText: 'https://...',
                        prefixIcon: Icon(
                          Icons.open_in_new,
                          color: _infoTextColor(ctx),
                        ),
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : AppColors.lightSecondary,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: Text(
                'إلغاء'.tr(ctx),
                style: TextStyle(color: AppColors.secondaryText(ctx)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDlg(() => saving = true);

                      final res = await CommunityApp.submitNewApp(
                        appName: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        playStoreUrl: playCtrl.text.trim(),
                        testUrl: testCtrl.text.trim(),
                        ownerName: _currentUserName,
                      );
                      setDlg(() => saving = false);

                      if (ctx.mounted) Navigator.pop(ctx);
                      if (res['success'] == true) {
                        await _loadMyApps();
                        _tabController.animateTo(1);
                        _showSnack(
                          '✅ تم إرسال البرنامج لمراجعة الآدمن! سيتم إشعارك فور اعتماده.'
                              .tr(ctx),
                          isError: false,
                        );
                      } else {
                        _showSnack(
                          (res['message'] ?? 'فشلت الإضافة').toString().tr(ctx),
                        );
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'إرسال للمراجعة'.tr(ctx),
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSendFeedbackDialog(
    BuildContext context,
    int appId,
    String appName,
  ) {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    String selectedType = 'bug';
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Theme.of(ctx).dividerColor.withValues(alpha: 0.3),
            ),
          ),
          title: Row(
            children: [
              Icon(Icons.feedback_outlined, color: _feedbackColor(ctx)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${'إرسال ملاحظة / بلاغ إلى صاحب'.tr(ctx)} ($appName)',
                  style: GoogleFonts.lexend(
                    color: AppColors.text(ctx),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نوع الملاحظة:'.tr(ctx),
                    style: TextStyle(
                      color: AppColors.secondaryText(ctx),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    dropdownColor: AppColors.surface(ctx),
                    style: TextStyle(color: AppColors.text(ctx)),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Theme.of(ctx).inputDecorationTheme.fillColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'bug',
                        child: Text('🐞 مشكلة تقنية / Bug'.tr(ctx)),
                      ),
                      DropdownMenuItem(
                        value: 'suggestion',
                        child: Text('💡 اقتراح للتحسين'.tr(ctx)),
                      ),
                      DropdownMenuItem(
                        value: 'praise',
                        child: Text('⭐ انطباع وتقييم إيجابي'.tr(ctx)),
                      ),
                      DropdownMenuItem(
                        value: 'other',
                        child: Text('📝 ملاحظة أخرى'.tr(ctx)),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => selectedType = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    style: TextStyle(color: AppColors.text(ctx)),
                    decoration: InputDecoration(
                      labelText: 'عنوان الملاحظة'.tr(ctx),
                      labelStyle: TextStyle(
                        color: AppColors.secondaryText(ctx),
                      ),
                      filled: true,
                      fillColor: Theme.of(ctx).inputDecorationTheme.fillColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: msgCtrl,
                    maxLines: 4,
                    style: TextStyle(color: AppColors.text(ctx)),
                    decoration: InputDecoration(
                      labelText: 'تفاصيل الملاحظة أو المشكلة'.tr(ctx),
                      labelStyle: TextStyle(
                        color: AppColors.secondaryText(ctx),
                      ),
                      hintText:
                          'اشرح ما واجهته بالتفصيل لمساعدة المطور في تحسين برنامجه...'
                              .tr(ctx),
                      hintStyle: TextStyle(
                        color: AppColors.secondaryText(ctx),
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: Theme.of(ctx).inputDecorationTheme.fillColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Divider(
                    color: Theme.of(ctx).dividerColor.withValues(alpha: 0.35),
                    height: 30,
                  ),
                  Text(
                    'سجل ملاحظاتك السابقة على هذا البرنامج:'.tr(ctx),
                    style: GoogleFonts.lexend(
                      color: _feedbackColor(ctx),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<List<AppFeedback>>(
                    future: AppFeedback.fetchMyFeedbackForApp(
                      appId,
                      _currentUid ?? '',
                    ),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      final list = snap.data ?? [];
                      if (list.isEmpty) {
                        return Text(
                          'لا توجد ملاحظات سابقة مرسلة منك'.tr(context),
                          style: TextStyle(
                            color: AppColors.secondaryText(context),
                            fontSize: 11,
                          ),
                        );
                      }
                      return Column(
                        children: list.map((fb) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surface(context),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        fb.title,
                                        style: TextStyle(
                                          color: AppColors.text(context),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: fb.status == 'resolved'
                                            ? Colors.green.withValues(
                                                alpha: 0.2,
                                              )
                                            : Colors.orange.withValues(
                                                alpha: 0.2,
                                              ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        fb.status == 'resolved'
                                            ? 'تم الرد ✅'.tr(context)
                                            : 'بانتظار الرد'.tr(context),
                                        style: TextStyle(
                                          color: fb.status == 'resolved'
                                              ? _successTextColor(context)
                                              : _warningTextColor(context),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  fb.message,
                                  style: TextStyle(
                                    color: AppColors.secondaryText(context),
                                    fontSize: 11,
                                  ),
                                ),
                                if (fb.ownerReply != null &&
                                    fb.ownerReply!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'رد المطور:'.tr(context),
                                          style: TextStyle(
                                            color: _feedbackColor(ctx),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            fb.ownerReply!,
                                            style: TextStyle(
                                              color: AppColors.text(context),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSending ? null : () => Navigator.pop(ctx),
              child: Text(
                'إلغاء'.tr(ctx),
                style: TextStyle(color: AppColors.secondaryText(ctx)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade700,
              ),
              onPressed: isSending
                  ? null
                  : () async {
                      if (titleCtrl.text.trim().isEmpty ||
                          msgCtrl.text.trim().isEmpty) {
                        _showSnack('يرجى ملء العنوان والتفاصيل'.tr(context));
                        return;
                      }
                      setDlg(() => isSending = true);
                      final res = await AppFeedback.sendFeedback(
                        appId: appId,
                        feedbackType: selectedType,
                        title: titleCtrl.text.trim(),
                        message: msgCtrl.text.trim(),
                        senderName: _currentUserName,
                      );
                      setDlg(() => isSending = false);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (res['success'] == true) {
                        _showSnack(
                          '✅ تم إرسال ملاحظتك للمطور بنجاح وتم إشعاره بها.'.tr(
                            context,
                          ),
                          isError: false,
                        );
                      } else {
                        _showSnack(
                          (res['message'] ?? 'فشل الإرسال').toString().tr(
                            context,
                          ),
                        );
                      }
                    },
              child: isSending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'إرسال للمطور'.tr(ctx),
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOwnerFeedbackDialog(
    BuildContext context,
    int appId,
    String appName,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Theme.of(ctx).dividerColor.withValues(alpha: 0.3),
            ),
          ),
          title: Row(
            children: [
              Icon(Icons.mark_chat_unread_outlined, color: _feedbackColor(ctx)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${'ملاحظات وبلاغات المختبرين لـ'.tr(ctx)} ($appName)',
                  style: GoogleFonts.lexend(
                    color: AppColors.text(ctx),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 550,
            height: 480,
            child: FutureBuilder<List<AppFeedback>>(
              future: AppFeedback.fetchForApp(appId),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data ?? [];
                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'لا توجد أي ملاحظات واردة من المختبرين حتى الآن'.tr(
                        context,
                      ),
                      style: TextStyle(color: AppColors.secondaryText(context)),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (c, i) {
                    final fb = list[i];
                    final replyCtrl = TextEditingController();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).dividerColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                fb.feedbackType == 'bug'
                                    ? '🐞 مشكلة'.tr(context)
                                    : (fb.feedbackType == 'suggestion'
                                          ? '💡 اقتراح'.tr(context)
                                          : '📝 ملاحظة'.tr(context)),
                                style: TextStyle(
                                  color: _warningTextColor(context),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  fb.title,
                                  style: TextStyle(
                                    color: AppColors.text(context),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Text(
                                '${'من:'.tr(context)} ${fb.senderName}',
                                style: TextStyle(
                                  color: AppColors.secondaryText(context),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            fb.message,
                            style: TextStyle(
                              color: AppColors.secondaryText(context),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                          if (fb.ownerReply != null &&
                              fb.ownerReply!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ردك:'.tr(context),
                                    style: TextStyle(
                                      color: _successTextColor(context),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      fb.ownerReply!,
                                      style: TextStyle(
                                        color: AppColors.text(context),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            Divider(
                              color: Theme.of(context).dividerColor,
                              height: 16,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: replyCtrl,
                                    style: TextStyle(
                                      color: AppColors.text(context),
                                      fontSize: 12,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'اكتب ردك على المستخدم...'.tr(
                                        context,
                                      ),
                                      hintStyle: TextStyle(
                                        color: AppColors.secondaryText(context),
                                        fontSize: 11,
                                      ),
                                      isDense: true,
                                      filled: true,
                                      fillColor: Theme.of(
                                        context,
                                      ).inputDecorationTheme.fillColor,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (replyCtrl.text.trim().isEmpty) return;
                                    final res = await AppFeedback.replyFeedback(
                                      feedbackId: fb.id,
                                      reply: replyCtrl.text.trim(),
                                    );
                                    if (res['success'] == true) {
                                      _showSnack(
                                        'تم إرسال ردك للمستخدم وإشعاره به'.tr(
                                          context,
                                        ),
                                        isError: false,
                                      );
                                      setDlg(() {});
                                    }
                                  },
                                  child: Text(
                                    'رد'.tr(context),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'إغلاق'.tr(ctx),
                style: TextStyle(color: AppColors.secondaryText(ctx)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnack(String msg, {bool isError = true}) {
    if (!mounted) return;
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 750;
    final unreadNotifs = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        elevation: 0,
        title: Text(
          '🤝 منصة اختبار ومشاركة البرامج (15 يوم)'.tr(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            fontSize: isMobile ? 15 : 17,
            color: AppColors.text(context),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showCommunityGuide,
            tooltip: 'شرح المجتمع'.tr(context),
            icon: const Icon(
              Icons.help_outline_rounded,
              color: AppColors.primary,
            ),
          ),
          if (_isAdmin)
            TextButton.icon(
              icon: Icon(
                Icons.admin_panel_settings,
                color: _warningTextColor(context),
                size: 18,
              ),
              label: Text(
                'لوحة الآدمن',
                style: GoogleFonts.lexend(
                  color: _warningTextColor(context),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CommunityAdminPage()),
              ),
            ),
          if (_isLoggedIn) ...[
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.primary,
                  ),
                  onPressed: () => _showNotificationsDialog(context),
                  tooltip: 'الإشعارات'.tr(context),
                ),
                if (unreadNotifs > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$unreadNotifs',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.refresh, color: AppColors.primary),
              onPressed: _refreshAll,
              tooltip: 'تحديث'.tr(context),
            ),
          ],
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(_isLoggedIn ? 120 : 50),
          child: Column(
            children: [
              if (_isLoggedIn && _wallet != null)
                _buildBankWalletBar(isDark, isMobile),
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.secondaryText(context),
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  _buildTab(
                    Icons.explore_rounded,
                    'استكشاف البرامج المتاحة'.tr(context),
                  ),
                  _buildTab(
                    Icons.my_library_books_rounded,
                    'برامجي'.tr(context),
                    badge: _myApps.length,
                  ),
                  _buildTab(
                    Icons.star_rounded,
                    'انضممت إليها (المواظبة)'.tr(context),
                    badge: _joinedApps.length,
                  ),
                  _buildTab(
                    Icons.assignment_ind_rounded,
                    'طلبات الانضمام لبرامجي'.tr(context),
                    badge: _incomingRequests.length,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildExploreTab(isDark, isMobile),
          _isLoggedIn ? _buildMyAppsTab(isDark, isMobile) : _buildLoginPrompt(),
          _isLoggedIn ? _buildJoinedTab(isDark, isMobile) : _buildLoginPrompt(),
          _isLoggedIn
              ? _buildRequestsTab(isDark, isMobile)
              : _buildLoginPrompt(),
        ],
      ),
      floatingActionButton: _isLoggedIn
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                'أضف برنامجك للمراجعة'.tr(context),
                style: GoogleFonts.lexend(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () => _showAddAppDialog(context, isDark),
            )
          : null,
    );
  }

  Widget _buildBankWalletBar(bool isDark, bool isMobile) {
    final w = _wallet!;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface
            : AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _walletItem(
                context,
                'الجميلات المتاحة'.tr(context),
                '${w.availablePoints.toStringAsFixed(1)} ⭐',
                _successTextColor(context),
              ),
              const SizedBox(width: 14),
              _walletItem(
                context,
                'الجميلات المحجوزة'.tr(context),
                '${w.reservedPoints.toStringAsFixed(1)} 🔒',
                _warningTextColor(context),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 14),
                _walletItem(
                  context,
                  'إجمالي المكسب'.tr(context),
                  '${w.totalEarned.toStringAsFixed(1)} 🏆',
                  _warningTextColor(context),
                ),
              ],
            ],
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 10 : 14,
                vertical: 8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.chat_outlined, size: 16),
            label: Text(
              (isMobile ? 'طلب باقة' : 'طلب باقة عبر الدعم').tr(context),
              style: GoogleFonts.lexend(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: _openJamilaSupport,
          ),
        ],
      ),
    );
  }

  Future<void> _openJamilaSupport() async {
    final plan = await JamilaSupportDialog.show(context);
    if (!mounted || plan == null) return;

    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    final message = [
      isEnglish
          ? 'Hello, I would like to request this Jamila package:'
          : 'مرحباً، أريد طلب باقة الجميلات التالية:',
      '${isEnglish ? 'Package' : 'الباقة'}: ${plan.title}',
      '${isEnglish ? 'Credits' : 'الكمية'}: ${plan.pointsAmount.toStringAsFixed(0)} ${isEnglish ? 'Jamilas' : 'جميلة'}',
      '${isEnglish ? 'Price' : 'السعر'}: ${plan.priceEgp.toStringAsFixed(2)} ${isEnglish ? 'EGP' : 'ج.م'}',
      if (plan.description.isNotEmpty)
        '${isEnglish ? 'Details' : 'التفاصيل'}: ${plan.description}',
    ].join('\n');

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SupportChatPage(initialMessage: message),
      ),
    );
  }

  void _showInsufficientPointsDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 28,
            ),
            const SizedBox(width: 10),
            Text(
              'رصيد الجميلات غير كافٍ'.tr(ctx),
              style: GoogleFonts.lexend(
                color: AppColors.text(ctx),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: TextStyle(
                color: AppColors.secondaryText(ctx),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'لقبول هذا المختبر، تحتاج لحجز 1 جميلة طوال فترة اختباره (15 يوماً). اختر باقة وتواصل مع الإدارة عبر الشات لمراجعة الطلب.'
                  .tr(ctx),
              style: TextStyle(
                color: AppColors.secondaryText(ctx),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء'.tr(ctx),
              style: TextStyle(color: AppColors.secondaryText(ctx)),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            icon: const Icon(
              Icons.chat_outlined,
              color: Colors.white,
              size: 18,
            ),
            label: Text(
              'اختر باقة وتواصل معنا'.tr(ctx),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _openJamilaSupport();
            },
          ),
        ],
      ),
    );
  }

  Widget _walletItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.secondaryText(context),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Tab _buildTab(IconData icon, String label, {int badge = 0}) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.lexend(fontSize: 12)),
          if (badge > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── تاب 1: استكشاف البرامج المعتمدة ──────────────────────────
  Widget _buildExploreTab(bool isDark, bool isMobile) {
    if (_loadingPublic) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (_publicApps.isEmpty) {
      return Center(
        child: Text(
          'لا توجد برامج منشورة حالياً، أو بانتظار اعتماد الآدمن للبرامج الجديدة'
              .tr(context),
          style: GoogleFonts.lexend(
            color: AppColors.secondaryText(context),
            fontSize: 14,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 20,
      ),
      itemCount: _publicApps.length,
      itemBuilder: (ctx, i) {
        final app = _publicApps[i];
        final myStatus = _myRequestStatus[app.id];
        final isOwner = _currentUid == app.ownerUid;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: Theme.of(ctx).dividerColor.withValues(alpha: 0.3),
            ),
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
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.text(ctx),
                            ),
                          ),
                          Text(
                            '${'المبرمج:'.tr(ctx)} ${app.ownerName}',
                            style: TextStyle(
                              color: AppColors.secondaryText(ctx),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.blue.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        app.isBatchStarted
                            ? 'المرحلة جارية 🚀'.tr(ctx)
                            : '${'المقبولين:'.tr(ctx)} ${app.acceptedMembersCount}/15',
                        style: TextStyle(
                          color: _infoTextColor(ctx),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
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
                const SizedBox(height: 16),
                if (isOwner)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '👑 هذا برنامجك الخاص (تابع التقديم في تاب برامجي)'.tr(
                          ctx,
                        ),
                        style: TextStyle(
                          color: _warningTextColor(ctx),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  )
                else
                  _buildApplyButton(app, myStatus, ctx),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildApplyButton(
    CommunityApp app,
    String? status,
    BuildContext context,
  ) {
    if (status == 'member') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            '✅ أنت عضو مقبول بهذا البرنامج (انظر تاب انضممت إليها)'.tr(context),
            style: TextStyle(color: _successTextColor(context), fontSize: 12),
          ),
        ),
      );
    }
    if (status == 'pending') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            '⏳ تم إرسال طلبك وبانتظار موافقة صاحب البرنامج وحجز الجميلة'.tr(
              context,
            ),
            style: TextStyle(color: _warningTextColor(context), fontSize: 12),
          ),
        ),
      );
    }
    if (status == 'rejected') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            '❌ تم رفض طلبك من قبل صاحب البرنامج'.tr(context),
            style: TextStyle(color: _errorTextColor(context), fontSize: 12),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: () async {
          if (!_isLoggedIn) {
            _showSnack('يرجى تسجيل الدخول أولاً للتقديم'.tr(context));
            return;
          }
          final res = await JoinRequest.apply(
            appId: app.id!,
            requesterName: _currentUserName,
          );
          if (res['success'] == true) {
            _showSnack(
              '✅ تم إرسال طلب الانضمام بنجاح! سيتم إشعار صاحب البرنامج.'.tr(
                context,
              ),
              isError: false,
            );
            _loadPublicApps();
          } else {
            _showSnack(
              (res['message'] ?? 'فشل التقديم').toString().tr(context),
            );
          }
        },
        icon: const Icon(Icons.person_add, color: Colors.white, size: 18),
        label: Text(
          'تقديم طلب انضمام واستخدام لمدة 15 يوم'.tr(context),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ── تاب 2: برامجي (مع قائمة المقبولين لكل برنامج) ──────────────
  Widget _buildMyAppsTab(bool isDark, bool isMobile) {
    if (_loadingMyApps)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    if (_myApps.isEmpty) {
      return Center(
        child: Text(
          'لم تضف أي برامج بعد. اضغط على الزر بالأسفل لإضافة برنامجك.'.tr(
            context,
          ),
          style: GoogleFonts.lexend(color: AppColors.secondaryText(context)),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 20,
      ),
      itemCount: _myApps.length,
      itemBuilder: (ctx, i) {
        final app = _myApps[i];
        final statusColor = app.status == 'approved'
            ? _successTextColor(ctx)
            : (app.status == 'rejected'
                  ? _errorTextColor(ctx)
                  : _warningTextColor(ctx));
        final statusText = app.status == 'approved'
            ? 'معتمد ونشط'.tr(ctx)
            : (app.status == 'rejected'
                  ? 'مرفوض من الآدمن'.tr(ctx)
                  : 'بانتظار مراجعة الآدمن'.tr(ctx));

        return Card(
          margin: const EdgeInsets.only(bottom: 20),
          color: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: Theme.of(ctx).dividerColor.withValues(alpha: 0.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: statusColor.withValues(alpha: 0.15),
                      child: Icon(Icons.apps, color: statusColor),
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
                            app.isBatchStarted
                                ? 'مرحلة الـ 15 يوماً نشطة 🚀'.tr(ctx)
                                : '${'المقبولين:'.tr(ctx)} ${app.acceptedMembersCount}/15',
                            style: TextStyle(
                              color: AppColors.secondaryText(ctx),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (app.status == 'rejected' &&
                    app.rejectionReason != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${'سبب الرفض:'.tr(ctx)} ${app.rejectionReason}',
                    style: TextStyle(color: _errorTextColor(ctx), fontSize: 12),
                  ),
                ],
                Divider(color: Theme.of(ctx).dividerColor, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'قائمة المستخدمين المقبولين لاختبار هذا البرنامج:'.tr(
                        ctx,
                      ),
                      style: GoogleFonts.lexend(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _feedbackColor(ctx),
                        side: BorderSide(color: _feedbackColor(ctx)),
                      ),
                      icon: const Icon(
                        Icons.mark_chat_unread_outlined,
                        size: 16,
                      ),
                      label: Text(
                        'ملاحظات وبلاغات المختبرين 💬'.tr(ctx),
                        style: TextStyle(fontSize: 12),
                      ),
                      onPressed: () => _showOwnerFeedbackDialog(
                        context,
                        app.id!,
                        app.appName,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FutureBuilder<List<AppMember>>(
                  future: AppMember.fetchAcceptedForApp(app.id!),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final members = snap.data ?? [];
                    if (members.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'لا يوجد مستخدمين مقبولين حتى الآن. تابع طلبات الانضمام في التاب المخصص.'
                              .tr(context),
                          style: TextStyle(
                            color: AppColors.secondaryText(context),
                            fontSize: 12,
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: members.map((m) {
                        final isCompleted15 = m.daysCompleted >= 15;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkBg
                                : AppColors.lightSecondary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: isCompleted15
                                    ? Colors.green
                                    : AppColors.primary,
                                child: Text(
                                  '${m.daysCompleted}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.memberName,
                                      style: TextStyle(
                                        color: AppColors.text(context),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      m.status == 'dropped'
                                          ? 'تم الاستبعاد (تخطي يوم)'.tr(
                                              context,
                                            )
                                          : '${'الأيام:'.tr(context)} ${m.daysCompleted}/15 | ${'آخر استخدام:'.tr(context)} ${m.lastLoggedDate != null ? m.lastLoggedDate!.toString().split(' ')[0] : 'لم يبدأ'.tr(context)}',
                                      style: TextStyle(
                                        color: m.status == 'dropped'
                                            ? _errorTextColor(context)
                                            : AppColors.secondaryText(context),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isCompleted15 && !m.pointAwarded)
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF087F5B),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                  ),
                                  onPressed: () async {
                                    final res = await AppMember.awardPoint(
                                      m.id!,
                                    );
                                    _showSnack(
                                      res['message'] ?? '',
                                      isError: res['success'] != true,
                                    );
                                    _loadMyApps();
                                    _loadWallet();
                                  },
                                  child: Text(
                                    'تسليم الجميلة ⭐'.tr(context),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                )
                              else if (m.pointAwarded)
                                Text(
                                  'تم تسليم الجميلة ✅'.tr(context),
                                  style: TextStyle(
                                    color: _successTextColor(context),
                                    fontSize: 11,
                                  ),
                                )
                              else
                                Text(
                                  '${'متبقي:'.tr(context)} ${m.remainingDays} ${Localizations.localeOf(context).languageCode == 'ar' ? 'يوم' : 'days'}',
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
              ],
            ),
          ),
        );
      },
    );
  }

  // ── تاب 3: البرامج التي انضممت إليها (المواظبة اليومية) ─────────
  Widget _buildJoinedTab(bool isDark, bool isMobile) {
    if (_loadingJoined)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    if (_joinedApps.isEmpty) {
      return Center(
        child: Text(
          'لم تنضم لأي برنامج بعد، اذهب لتاب الاستكشاف وقدّم طلبك.'.tr(context),
          style: GoogleFonts.lexend(color: AppColors.secondaryText(context)),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 20,
      ),
      itemCount: _joinedApps.length,
      itemBuilder: (ctx, i) {
        final m = _joinedApps[i];
        final isCompleted15 = m.daysCompleted >= 15;

        return Card(
          margin: const EdgeInsets.only(bottom: 20),
          color: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: Theme.of(ctx).dividerColor.withValues(alpha: 0.3),
            ),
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
                      child: const Icon(Icons.star, color: Colors.amber),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.appName,
                            style: GoogleFonts.lexend(
                              color: AppColors.text(ctx),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            m.isBatchStarted
                                ? 'المرحلة نشطة (15 يوماً متواصلة)'.tr(ctx)
                                : '${'في انتظار اكتمال 15 مستخدم لبدء العداد'.tr(ctx)} (${m.acceptedMembersCount}/15)',
                            style: TextStyle(
                              color: m.isBatchStarted
                                  ? _successTextColor(ctx)
                                  : _warningTextColor(ctx),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Localizations.localeOf(ctx).languageCode == 'ar'
                          ? '${m.daysCompleted} / 15 يوم'
                          : '${m.daysCompleted} / 15 days',
                      style: GoogleFonts.lexend(
                        color: AppColors.text(ctx),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // شريط التقدم
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: m.progressRatio,
                    backgroundColor: Theme.of(
                      ctx,
                    ).dividerColor.withValues(alpha: 0.35),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCompleted15 ? Colors.green : AppColors.primary,
                    ),
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 14),
                // روابط البرنامج
                Wrap(
                  spacing: 10,
                  children: [
                    if (m.playStoreUrl.isNotEmpty)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                        ),
                        icon: const Icon(
                          Icons.shop,
                          color: Colors.white,
                          size: 16,
                        ),
                        label: Text(
                          'فتح في Google Play'.tr(ctx),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () async {
                          final uri = Uri.tryParse(m.playStoreUrl);
                          if (uri != null && await canLaunchUrl(uri))
                            launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                        },
                      ),
                    if (m.testUrl.isNotEmpty)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _infoTextColor(ctx),
                        ),
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: Text(
                          'رابط التجربة'.tr(ctx),
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final uri = Uri.tryParse(m.testUrl);
                          if (uri != null && await canLaunchUrl(uri))
                            launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                        },
                      ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      icon: const Icon(
                        Icons.feedback_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      label: Text(
                        'إرسال ملاحظة / بلاغ للمطور 💬'.tr(ctx),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      onPressed: () =>
                          _showSendFeedbackDialog(context, m.appId, m.appName),
                    ),
                  ],
                ),
                Divider(color: Theme.of(ctx).dividerColor, height: 24),
                // قسم تأكيد الجلسة اليومية
                if (m.status == 'dropped')
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${'❌ تم استبعادك من هذا البرنامج:'.tr(ctx)} ${m.dropReason ?? 'لتخطي يوم دون استخدام'.tr(ctx)}',
                      style: TextStyle(
                        color: _errorTextColor(ctx),
                        fontSize: 13,
                      ),
                    ),
                  )
                else if (isCompleted15)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        m.pointAwarded
                            ? '🎉 تهانينا! استلمت الجميلة كاملة في محفظتك.'.tr(
                                ctx,
                              )
                            : '🎉 أكملت 15 يوماً بنجاح! بانتظار فحص لايف البرنامج وتسليم الجميلة لك.'
                                  .tr(ctx),
                        style: TextStyle(
                          color: _successTextColor(ctx),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                else if (!m.isBatchStarted)
                  Text(
                    '⏳ سيبدأ تسجيل الأيام فور اكتمال 15 مستخدماً مقبولاً في هذا البرنامج.'
                        .tr(ctx),
                    style: TextStyle(
                      color: AppColors.secondaryText(ctx),
                      fontSize: 12,
                    ),
                  )
                else if (m.hasLoggedToday)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '✔️ تم تسجيل وتأكيد استخدام اليوم بنجاح! نراك غداً لمتابعة الـ 15 يوماً دون انقطاع.'
                            .tr(ctx),
                        style: TextStyle(
                          color: AppColors.text(ctx),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  )
                else if (m.sessionActive)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'أنت الآن في جلسة استخدام نشطة. اضغط تأكيد بعد الانتهاء:'
                              .tr(ctx),
                          style: TextStyle(
                            color: _warningTextColor(ctx),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF087F5B),
                        ),
                        onPressed: () async {
                          // التحقق من الاستخدام الفعلي على أندرويد
                          final packageName =
                              AppUsageService.extractPackageName(
                                m.playStoreUrl,
                              );
                          if (AppUsageService.isAndroidSupported &&
                              packageName != null) {
                            final durationSec =
                                await AppUsageService.getForegroundUsageSeconds(
                                  packageName: packageName,
                                  startTime:
                                      m.currentSessionStart ??
                                      DateTime.now().subtract(
                                        const Duration(hours: 1),
                                      ),
                                );

                            if (durationSec < 45) {
                              if (context.mounted) {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: AppColors.surface(ctx),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    title: Row(
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          color: Colors.orange,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'لم يتم رصد استخدام فعلي!'.tr(ctx),
                                          style: TextStyle(
                                            color: AppColors.text(ctx),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    content: Text(
                                      '${'يراقب DozzaX التطبيق للتأكد من استخدامه الفعلي.'.tr(ctx)} ${Localizations.localeOf(ctx).languageCode == 'ar' ? 'تم رصد ($durationSec ثانية) فقط في واجهة هاتفك!' : 'Detected $durationSec seconds of foreground usage.'}\n\n${'يرجى فتح التطبيق واستخدامه لمدة دقيقة على الأقل ثم العودة لتأكيد اليوم واحتساب الجميلة.'.tr(ctx)}',
                                      style: TextStyle(
                                        color: AppColors.secondaryText(ctx),
                                        fontSize: 13,
                                        height: 1.5,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: Text(
                                          'حسناً، سأستخدمه الآن'.tr(ctx),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return;
                            } else {
                              _showSnack(
                                '${'تم التحقق آلياً! وقت استخدامك الفعلي:'.tr(context)} ${durationSec ~/ 60} ${'دقيقة و'.tr(context)} ${durationSec % 60} ${'ثانية.'.tr(context)}',
                                isError: false,
                              );
                            }
                          }

                          final res = await AppMember.endDailySession(m.id!);
                          _showSnack(
                            res['message'] ?? '',
                            isError: res['success'] != true,
                          );
                          _loadJoinedApps();
                        },
                        child: Text(
                          'تأكيد إنهاء استخدام اليوم'.tr(ctx),
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'لم تسجل استخدام اليوم بعد! تجنب تفويت اليوم حتى لا يتم استبعادك تلقائياً:'
                              .tr(ctx),
                          style: TextStyle(
                            color: _warningTextColor(ctx),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        icon: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 16,
                        ),
                        label: Text(
                          'بدء استخدام البرنامج اليوم'.tr(ctx),
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        onPressed: () async {
                          // فحص أندرويد قبل البدء: هل التطبيق مثبت وهل إذن الوصول ممنوح؟
                          final packageName =
                              AppUsageService.extractPackageName(
                                m.playStoreUrl,
                              );
                          if (AppUsageService.isAndroidSupported &&
                              packageName != null) {
                            final installed =
                                await AppUsageService.isAppInstalled(
                                  packageName,
                                );
                            if (!installed) {
                              _showSnack(
                                '${'⚠️ تطبيق'.tr(context)} (${m.appName}) ${'غير مثبت على هاتفك! يرجى تثبيته أولاً من Google Play لتتمكن من استخدامه.'.tr(context)}',
                                isError: true,
                              );
                              return;
                            }

                            final hasPerm =
                                await AppUsageService.hasUsagePermission();
                            if (!hasPerm) {
                              if (context.mounted) {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: AppColors.surface(ctx),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    title: Text(
                                      'إذن مراقبة الاستخدام مطلوب'.tr(ctx),
                                      style: TextStyle(
                                        color: AppColors.text(ctx),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    content: Text(
                                      'للتحقق من أنك استخدمت البرنامج المحمل فعلياً واحتساب الجميلات لك، يتطلب أندرويد تفعيل إذن "الوصول إلى بيانات الاستخدام" لـ DozzaX.'
                                          .tr(ctx),
                                      style: TextStyle(
                                        color: AppColors.secondaryText(ctx),
                                        fontSize: 13,
                                        height: 1.5,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: Text('إلغاء'.tr(ctx)),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                        ),
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          AppUsageService.requestUsagePermission();
                                        },
                                        child: Text(
                                          'تفعيل الإذن من الإعدادات'.tr(ctx),
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return;
                            }
                          }

                          final res = await AppMember.startDailySession(m.id!);
                          _showSnack(
                            res['message'] ?? '',
                            isError: res['success'] != true,
                          );
                          _loadJoinedApps();
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── تاب 4: طلبات الانضمام لبرامجي (مع فحص وحجز الجميلات) ─────────
  Widget _buildRequestsTab(bool isDark, bool isMobile) {
    if (_loadingRequests)
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    if (_incomingRequests.isEmpty) {
      return Center(
        child: Text(
          'لا توجد طلبات انضمام جديدة لبرامجك'.tr(context),
          style: GoogleFonts.lexend(color: AppColors.secondaryText(context)),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 20,
      ),
      itemCount: _incomingRequests.length,
      itemBuilder: (ctx, i) {
        final req = _incomingRequests[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          color: AppColors.surface(ctx),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: Theme.of(ctx).dividerColor.withValues(alpha: 0.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  child: Text(
                    req.requesterName.isNotEmpty
                        ? req.requesterName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        req.requesterName,
                        style: TextStyle(
                          color: AppColors.text(ctx),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${'يريد الانضمام لبرنامج:'.tr(ctx)} ${req.appName}',
                        style: TextStyle(
                          color: AppColors.secondaryText(ctx),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _errorTextColor(ctx),
                  ),
                  onPressed: () async {
                    final res = await JoinRequest.reject(req.id!);
                    _showSnack(
                      (res['success'] == true ? 'تم رفض الطلب' : 'فشل الرفض')
                          .tr(context),
                    );
                    _loadIncomingRequests();
                  },
                  child: Text('رفض'.tr(ctx)),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF087F5B),
                  ),
                  onPressed: () async {
                    // فحص وقبول وحجز الجميلة
                    final res = await JoinRequest.accept(req.id!);
                    if (res['success'] == true) {
                      _showSnack(
                        '✅ تم قبول المستخدم وحجز جميلة واحدة له!'.tr(context),
                        isError: false,
                      );
                      _loadIncomingRequests();
                      _loadMyApps();
                      _loadWallet();
                    } else {
                      // إظهار تنبيه بنفاد الجميلات مع زر الشحن بالبطاقة
                      _showInsufficientPointsDialog(
                        res['message'] ??
                            'نفذت الجميلات لديك! اختر باقة وتواصل مع الإدارة عبر الشات لمراجعة الطلب.'
                                .tr(context),
                      );
                    }
                  },
                  child: Text(
                    'قبول وحجز جميلة 🔒'.tr(ctx),
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, size: 60, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'يجب تسجيل الدخول للوصول إلى هذا القسم'.tr(context),
            style: GoogleFonts.lexend(
              color: AppColors.secondaryText(context),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: Text(
              'تسجيل الدخول'.tr(context),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
