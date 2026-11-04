import 'package:dozzax/constructor/myConstructors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dozzax/utils/currency_amounts.dart';
import 'package:flutter/material.dart';

// ==============================================================================
// نموذج المحفظة البنكية الآمنة للجميلات (User Wallet)
// ==============================================================================
class UserWallet {
  final String uid;
  final double availablePoints; // الجميلات المتاحة للاستخدام
  final double reservedPoints; // الجميلات المحجوزة للمستخدمين المقبولين
  final double totalEarned; // إجمالي الجميلات المكتسبة

  UserWallet({
    required this.uid,
    this.availablePoints = 0.0,
    this.reservedPoints = 0.0,
    this.totalEarned = 0.0,
  });

  factory UserWallet.fromJson(Map<String, dynamic> json) {
    return UserWallet(
      uid: json['uid']?.toString() ?? '',
      availablePoints: (json['available_points'] as num?)?.toDouble() ?? 0.0,
      reservedPoints: (json['reserved_points'] as num?)?.toDouble() ?? 0.0,
      totalEarned: (json['total_earned'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static Future<UserWallet?> fetchMyWallet() async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return null;
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_get_or_create_wallet',
        params: {'p_uid': uid},
      );
      if (res is Map<String, dynamic>) {
        return UserWallet.fromJson(res);
      }
    } catch (e) {
      debugPrint("Error fetching wallet: $e");
    }
    return null;
  }
}

// ==============================================================================
// نموذج الإشعار (App Notification)
// ==============================================================================
class AppNotification {
  final int id;
  final String recipientUid;
  final String title;
  final String message;
  final String type;
  final int? referenceAppId;
  final bool isRead;
  final DateTime? createdAt;

  AppNotification({
    required this.id,
    required this.recipientUid,
    required this.title,
    required this.message,
    required this.type,
    this.referenceAppId,
    this.isRead = false,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? 0,
      recipientUid: json['recipient_uid'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      referenceAppId: json['reference_app_id'],
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  static Future<List<AppNotification>> fetchMyNotifications() async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return [];
    try {
      final data = await Supabase.instance.client
          .from('app_notifications')
          .select()
          .or('recipient_uid.eq.$uid,recipient_uid.eq.ADMIN')
          .order('created_at', ascending: false)
          .limit(50);
      return (data as List).map((e) => AppNotification.fromJson(e)).toList();
    } catch (e) {
      debugPrint("Error fetching notifications: $e");
      return [];
    }
  }

  static Future<void> markAsRead(int notificationId) async {
    try {
      await Supabase.instance.client
          .from('app_notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      debugPrint("Error marking notification read: $e");
    }
  }
}

// ==============================================================================
// نموذج البرنامج المجتمعي (Community App)
// ==============================================================================
class CommunityApp extends MyConstructors {
  @override
  String get tableName => 'community_apps';

  String appName;
  String description;
  String playStoreUrl;
  String testUrl;
  String ownerUid;
  String ownerName;
  String
  status; // 'pending_admin', 'approved', 'rejected', 'completed', 'archived'
  String? rejectionReason;
  int acceptedMembersCount;
  bool isBatchStarted; // تبدأ عند اكتمال 15 مستخدم مقبول
  DateTime? batchStartedAt;
  bool isLiveConfirmed;
  String? adminNotes;
  bool isActive;

  CommunityApp({
    int? id,
    DateTime? date,
    this.appName = '',
    this.description = '',
    this.playStoreUrl = '',
    this.testUrl = '',
    this.ownerUid = '',
    this.ownerName = '',
    this.status = 'pending_admin',
    this.rejectionReason,
    this.acceptedMembersCount = 0,
    this.isBatchStarted = false,
    this.batchStartedAt,
    this.isLiveConfirmed = false,
    this.adminNotes,
    this.isActive = true,
  }) : super(id: id, date: date);

  factory CommunityApp.fromJson(Map<String, dynamic> json) {
    return CommunityApp(
      id: json['id'],
      date: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      appName: json['app_name'] ?? '',
      description: json['description'] ?? '',
      playStoreUrl: json['play_store_url'] ?? '',
      testUrl: json['test_url'] ?? '',
      ownerUid: json['owner_uid'] ?? '',
      ownerName: json['owner_name'] ?? '',
      status: json['status'] ?? 'pending_admin',
      rejectionReason: json['rejection_reason'],
      acceptedMembersCount: json['accepted_members_count'] ?? 0,
      isBatchStarted: json['is_batch_started'] ?? false,
      batchStartedAt: json['batch_started_at'] != null
          ? DateTime.tryParse(json['batch_started_at'])
          : null,
      isLiveConfirmed: json['is_live_confirmed'] ?? false,
      adminNotes: json['admin_notes'],
      isActive: json['is_active'] ?? true,
    )..updated = true;
  }

  /// إرسال برنامج جديد للمراجعة الآمنة
  static Future<Map<String, dynamic>> submitNewApp({
    required String appName,
    required String description,
    required String playStoreUrl,
    required String testUrl,
    required String ownerName,
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_submit_community_app',
        params: {
          'p_app_name': appName,
          'p_description': description,
          'p_play_store_url': playStoreUrl,
          'p_test_url': testUrl,
          'p_owner_name': ownerName,
        },
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      debugPrint("submitNewApp error: $e");
      return {'success': false, 'message': e.toString()};
    }
  }

  /// جلب البرامج المعتمدة المتاحة للاستكشاف والتقديم
  static Future<List<CommunityApp>> fetchPublicApproved() async {
    try {
      final data = await Supabase.instance.client
          .from('community_apps')
          .select()
          .eq('is_active', true)
          .eq('status', 'approved')
          .order('created_at', ascending: false);
      return (data as List).map((e) => CommunityApp.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchPublicApproved error: $e");
      return [];
    }
  }

  /// جلب برامج المستخدم (الخاصة به كصاحب برنامج)
  static Future<List<CommunityApp>> fetchMyApps(String uid) async {
    try {
      final data = await Supabase.instance.client
          .from('community_apps')
          .select()
          .eq('owner_uid', uid)
          .order('created_at', ascending: false);
      return (data as List).map((e) => CommunityApp.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchMyApps error: $e");
      return [];
    }
  }

  /// جلب البرامج لصفحة الآدمن حسب الحالة
  static Future<List<CommunityApp>> fetchAdminApps(String filterStatus) async {
    try {
      var query = Supabase.instance.client.from('community_apps').select();
      if (filterStatus == 'pending') {
        query = query.eq('status', 'pending_admin');
      } else if (filterStatus == 'rejected') {
        query = query.eq('status', 'rejected');
      } else if (filterStatus == 'completed') {
        query = query.or('status.eq.completed,is_batch_started.eq.true');
      } else if (filterStatus == 'approved') {
        query = query.eq('status', 'approved');
      }
      final data = await query.order('created_at', ascending: false);
      return (data as List).map((e) => CommunityApp.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchAdminApps error: $e");
      return [];
    }
  }

  /// مراجعة الآدمن للبرنامج (قبول أو رفض مع إشعار)
  static Future<Map<String, dynamic>> adminReview({
    required int appId,
    required bool approve,
    String rejectionReason = '',
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_admin_review_app',
        params: {
          'p_app_id': appId,
          'p_action': approve ? 'approve' : 'reject',
          'p_rejection_reason': rejectionReason,
        },
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

// ==============================================================================
// نموذج طلب الانضمام (Join Request)
// ==============================================================================
class JoinRequest extends MyConstructors {
  @override
  String get tableName => 'join_requests';

  int appId;
  String appName;
  String requesterUid;
  String requesterName;
  String ownerUid;
  String status; // 'pending', 'approved', 'rejected'

  JoinRequest({
    int? id,
    DateTime? date,
    this.appId = 0,
    this.appName = '',
    this.requesterUid = '',
    this.requesterName = '',
    this.ownerUid = '',
    this.status = 'pending',
  }) : super(id: id, date: date);

  factory JoinRequest.fromJson(Map<String, dynamic> json) {
    return JoinRequest(
      id: json['id'],
      date: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      appId: json['app_id'] ?? 0,
      appName: json['community_apps']?['app_name'] ?? json['app_name'] ?? '',
      requesterUid: json['requester_uid'] ?? '',
      requesterName: json['requester_name'] ?? '',
      ownerUid: json['owner_uid'] ?? '',
      status: json['status'] ?? 'pending',
    )..updated = true;
  }

  /// إرسال طلب انضمام
  static Future<Map<String, dynamic>> apply({
    required int appId,
    required String requesterName,
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_apply_for_app',
        params: {'p_app_id': appId, 'p_requester_name': requesterName},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// جلب الطلبات الواردة لبرامج صاحب العمل
  static Future<List<JoinRequest>> fetchIncoming(String ownerUid) async {
    try {
      final data = await Supabase.instance.client
          .from('join_requests')
          .select('*, community_apps(app_name)')
          .eq('owner_uid', ownerUid)
          .eq('status', 'pending')
          .order('created_at', ascending: false);
      return (data as List).map((e) => JoinRequest.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchIncoming error: $e");
      return [];
    }
  }

  /// جلب طلباتي الصادرة
  static Future<List<JoinRequest>> fetchMyRequests(String uid) async {
    try {
      final data = await Supabase.instance.client
          .from('join_requests')
          .select()
          .eq('requester_uid', uid);
      return (data as List).map((e) => JoinRequest.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// قبول المستخدم مع حجز جميلة بنكياً
  static Future<Map<String, dynamic>> accept(int requestId) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_owner_accept_member',
        params: {'p_request_id': requestId},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// رفض المستخدم
  static Future<Map<String, dynamic>> reject(int requestId) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_owner_reject_member',
        params: {'p_request_id': requestId},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

// ==============================================================================
// نموذج العضو المقبول والمختبر (App Member)
// ==============================================================================
class AppMember extends MyConstructors {
  @override
  String get tableName => 'app_members';

  int appId;
  String appName;
  String memberUid;
  String memberName;
  String status; // 'active', 'dropped', 'completed'
  String? dropReason;
  int daysCompleted; // 0 to 15
  DateTime? lastLoggedDate;
  bool sessionActive;
  DateTime? currentSessionStart;
  bool pointAwarded;

  // حقول مساعدة للبرنامج
  String playStoreUrl;
  String testUrl;
  bool isBatchStarted;
  int acceptedMembersCount;
  String ownerUid;

  AppMember({
    int? id,
    DateTime? date,
    this.appId = 0,
    this.appName = '',
    this.memberUid = '',
    this.memberName = '',
    this.status = 'active',
    this.dropReason,
    this.daysCompleted = 0,
    this.lastLoggedDate,
    this.sessionActive = false,
    this.currentSessionStart,
    this.pointAwarded = false,
    this.playStoreUrl = '',
    this.testUrl = '',
    this.isBatchStarted = false,
    this.acceptedMembersCount = 0,
    this.ownerUid = '',
  }) : super(id: id, date: date);

  factory AppMember.fromJson(Map<String, dynamic> json) {
    final appData = json['community_apps'] as Map<String, dynamic>?;
    return AppMember(
      id: json['id'],
      date: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      appId: json['app_id'] ?? 0,
      appName: appData?['app_name'] ?? json['app_name'] ?? '',
      memberUid: json['member_uid'] ?? '',
      memberName: json['member_name'] ?? '',
      status: json['status'] ?? 'active',
      dropReason: json['drop_reason'],
      daysCompleted: json['days_completed'] ?? 0,
      lastLoggedDate: json['last_logged_date'] != null
          ? DateTime.tryParse(json['last_logged_date'])
          : null,
      sessionActive: json['session_active'] ?? false,
      currentSessionStart: json['current_session_start'] != null
          ? DateTime.tryParse(json['current_session_start'])
          : null,
      pointAwarded: json['point_awarded'] ?? false,
      playStoreUrl: appData?['play_store_url'] ?? '',
      testUrl: appData?['test_url'] ?? '',
      isBatchStarted: appData?['is_batch_started'] ?? false,
      acceptedMembersCount: appData?['accepted_members_count'] ?? 0,
      ownerUid: appData?['owner_uid'] ?? '',
    )..updated = true;
  }

  /// هل سجل وأكمل اليوم؟
  bool get hasLoggedToday {
    if (lastLoggedDate == null) return false;
    final now = DateTime.now();
    return lastLoggedDate!.year == now.year &&
        lastLoggedDate!.month == now.month &&
        lastLoggedDate!.day == now.day;
  }

  /// الأيام المتبقية من أصل 15 يوماً
  int get remainingDays => (15 - daysCompleted).clamp(0, 15);

  /// نسبة الإنجاز للـ 15 يوماً
  double get progressRatio => (daysCompleted / 15.0).clamp(0.0, 1.0);

  /// جلب البرامج التي انضم إليها المستخدم (تاب "انضممت إليها")
  static Future<List<AppMember>> fetchMyJoinedApps(String uid) async {
    try {
      final data = await Supabase.instance.client
          .from('app_members')
          .select(
            '*, community_apps(app_name, play_store_url, test_url, is_batch_started, accepted_members_count, owner_uid)',
          )
          .eq('member_uid', uid)
          .order('created_at', ascending: false);
      return (data as List).map((e) => AppMember.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchMyJoinedApps error: $e");
      return [];
    }
  }

  /// جلب المستخدمين المقبولين لبرنامج معين (يعرضها صاحب البرنامج في بطاقة برنامجه)
  static Future<List<AppMember>> fetchAcceptedForApp(int appId) async {
    try {
      final data = await Supabase.instance.client
          .from('app_members')
          .select()
          .eq('app_id', appId)
          .order('days_completed', ascending: false);
      return (data as List).map((e) => AppMember.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchAcceptedForApp error: $e");
      return [];
    }
  }

  /// بدء جلسة الاستخدام لليوم
  static Future<Map<String, dynamic>> startDailySession(int memberId) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_member_start_daily_session',
        params: {'p_member_id': memberId},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// تأكيد إنهاء جلسة الاستخدام لليوم
  static Future<Map<String, dynamic>> endDailySession(int memberId) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_member_end_daily_session',
        params: {'p_member_id': memberId},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// منح الجميلة للمستخدم بعد 15 يوماً (من صاحب البرنامج أو الآدمن)
  static Future<Map<String, dynamic>> awardPoint(int memberId) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_award_point_to_member',
        params: {'p_member_id': memberId},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// اعتذار المستخدم أو حذفه مع فك الحجز
  static Future<Map<String, dynamic>> leaveOrDrop(
    int memberId, {
    String reason = 'اعتذار من المستخدم',
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_leave_or_drop_member',
        params: {'p_member_id': memberId, 'p_reason': reason},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

// ==============================================================================
// نموذج الملاحظات وبلاغات الأخطاء (App Feedback & Bug Reports)
// ==============================================================================
class AppFeedback {
  final int id;
  final int appId;
  final String senderUid;
  final String senderName;
  final String ownerUid;
  final String feedbackType; // 'bug', 'suggestion', 'praise', 'other'
  final String title;
  final String message;
  final String? ownerReply;
  final String status; // 'pending', 'resolved'
  final DateTime? createdAt;
  final DateTime? repliedAt;

  AppFeedback({
    required this.id,
    required this.appId,
    required this.senderUid,
    required this.senderName,
    required this.ownerUid,
    required this.feedbackType,
    required this.title,
    required this.message,
    this.ownerReply,
    required this.status,
    this.createdAt,
    this.repliedAt,
  });

  factory AppFeedback.fromJson(Map<String, dynamic> json) {
    return AppFeedback(
      id: json['id'] ?? 0,
      appId: json['app_id'] ?? 0,
      senderUid: json['sender_uid'] ?? '',
      senderName: json['sender_name'] ?? '',
      ownerUid: json['owner_uid'] ?? '',
      feedbackType: json['feedback_type'] ?? 'bug',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      ownerReply: json['owner_reply'],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      repliedAt: json['replied_at'] != null
          ? DateTime.tryParse(json['replied_at'])
          : null,
    );
  }

  /// إرسال ملاحظة لصاحب البرنامج
  static Future<Map<String, dynamic>> sendFeedback({
    required int appId,
    required String feedbackType,
    required String title,
    required String message,
    required String senderName,
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_send_app_feedback',
        params: {
          'p_app_id': appId,
          'p_feedback_type': feedbackType,
          'p_title': title,
          'p_message': message,
          'p_sender_name': senderName,
        },
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// جلب الملاحظات الخاصة ببرنامج معين (لصاحب البرنامج)
  static Future<List<AppFeedback>> fetchForApp(int appId) async {
    try {
      final data = await Supabase.instance.client
          .from('app_feedback')
          .select()
          .eq('app_id', appId)
          .order('created_at', ascending: false);
      return (data as List).map((e) => AppFeedback.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchForApp error: $e");
      return [];
    }
  }

  /// جلب ملاحظاتي التي أرسلتها لبرنامج معين
  static Future<List<AppFeedback>> fetchMyFeedbackForApp(
    int appId,
    String myUid,
  ) async {
    try {
      final data = await Supabase.instance.client
          .from('app_feedback')
          .select()
          .eq('app_id', appId)
          .eq('sender_uid', myUid)
          .order('created_at', ascending: false);
      return (data as List).map((e) => AppFeedback.fromJson(e)).toList();
    } catch (e) {
      debugPrint("fetchMyFeedbackForApp error: $e");
      return [];
    }
  }

  /// رد صاحب البرنامج على الملاحظة
  static Future<Map<String, dynamic>> replyFeedback({
    required int feedbackId,
    required String reply,
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_reply_app_feedback',
        params: {'p_feedback_id': feedbackId, 'p_reply': reply},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

// ==============================================================================
// نموذج باقة تسعير الجميلات (Jamila Pricing Plan)
// ==============================================================================
class JamilaPricingPlan {
  final int id;
  final String title;
  final String description;
  final double priceUsd;
  final double pointsAmount;
  final String badgeText;
  final bool isPopular;
  final bool isActive;
  final int displayOrder;
  final DateTime? createdAt;

  JamilaPricingPlan({
    required this.id,
    required this.title,
    this.description = '',
    required this.priceUsd,
    required this.pointsAmount,
    this.badgeText = '',
    this.isPopular = false,
    this.isActive = true,
    this.displayOrder = 0,
    this.createdAt,
  });

  /// تكلفة الجميلة الواحدة بالدولار في هذه الباقة
  double get pricePerPoint =>
      pointsAmount > 0 ? (priceUsd / pointsAmount) : 0.0;
  double get priceEgp => CurrencyAmounts.usdToEgp(priceUsd);

  factory JamilaPricingPlan.fromJson(Map<String, dynamic> json) {
    return JamilaPricingPlan(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      priceUsd: (json['price_usd'] as num?)?.toDouble() ?? 0.0,
      pointsAmount: (json['points_amount'] as num?)?.toDouble() ?? 0.0,
      badgeText: json['badge_text'] ?? '',
      isPopular: json['is_popular'] ?? false,
      isActive: json['is_active'] ?? true,
      displayOrder: json['display_order'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  /// جلب الباقات المتاحة للمستخدمين (النشطة فقط)
  static Future<List<JamilaPricingPlan>> fetchActivePlans() async {
    try {
      final data = await Supabase.instance.client
          .from('jamila_pricing_plans')
          .select()
          .eq('is_active', true)
          .order('display_order', ascending: true)
          .order('price_usd', ascending: true);
      return (data as List).map((e) => JamilaPricingPlan.fromJson(e)).toList();
    } catch (e) {
      debugPrint("Error fetching active pricing plans: $e");
      return [];
    }
  }

  /// جلب كافة الباقات للآدمن (نشطة وغير نشطة)
  static Future<List<JamilaPricingPlan>> fetchAllPlansAdmin() async {
    try {
      final data = await Supabase.instance.client
          .from('jamila_pricing_plans')
          .select()
          .order('display_order', ascending: true)
          .order('id', ascending: true);
      return (data as List).map((e) => JamilaPricingPlan.fromJson(e)).toList();
    } catch (e) {
      debugPrint("Error fetching admin plans: $e");
      return [];
    }
  }

  /// حفظ أو تعديل باقة تسعير (آدمن)
  static Future<Map<String, dynamic>> savePlanAdmin({
    int? id,
    required String title,
    required String description,
    required double priceUsd,
    required double pointsAmount,
    String badgeText = '',
    bool isPopular = false,
    bool isActive = true,
    int displayOrder = 0,
  }) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_admin_save_pricing_plan',
        params: {
          'p_id': id ?? 0,
          'p_title': title,
          'p_desc': description,
          'p_price_usd': priceUsd,
          'p_points_amount': pointsAmount,
          'p_badge': badgeText,
          'p_is_popular': isPopular,
          'p_is_active': isActive,
          'p_display_order': displayOrder,
        },
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// حذف باقة تسعير (آدمن)
  static Future<Map<String, dynamic>> deletePlanAdmin(int id) async {
    try {
      final res = await Supabase.instance.client.rpc(
        'fn_admin_delete_pricing_plan',
        params: {'p_id': id},
      );
      return Map<String, dynamic>.from(res);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

class CommunitySupportCustomer {
  final String uid;
  final String name;
  final String email;
  final DateTime? lastContactAt;
  final double availablePoints;
  final double reservedPoints;
  final double totalEarned;
  final bool isSuspended;

  const CommunitySupportCustomer({
    required this.uid,
    required this.name,
    required this.email,
    required this.lastContactAt,
    required this.availablePoints,
    required this.reservedPoints,
    required this.totalEarned,
    required this.isSuspended,
  });

  factory CommunitySupportCustomer.fromJson(Map<String, dynamic> json) {
    return CommunitySupportCustomer(
      uid: json['customer_uid']?.toString() ?? '',
      name: json['customer_name']?.toString() ?? '',
      email: json['customer_email']?.toString() ?? '',
      lastContactAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
      availablePoints: (json['available_points'] as num?)?.toDouble() ?? 0,
      reservedPoints: (json['reserved_points'] as num?)?.toDouble() ?? 0,
      totalEarned: (json['total_earned'] as num?)?.toDouble() ?? 0,
      isSuspended: json['is_suspended'] == true,
    );
  }

  static Future<List<CommunitySupportCustomer>> fetchAdminCustomers() async {
    final result = await Supabase.instance.client.rpc(
      'fn_admin_list_support_customers',
    );
    if (result is! List) {
      throw const FormatException('استجابة قائمة عملاء الدعم غير صالحة');
    }
    return result
        .map(
          (row) => CommunitySupportCustomer.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }

  static Future<Map<String, dynamic>> grantPlanAdmin({
    required String customerUid,
    required int planId,
    required String reason,
  }) async {
    final result = await Supabase.instance.client.rpc(
      'fn_admin_grant_pricing_plan',
      params: {
        'p_customer_uid': customerUid,
        'p_plan_id': planId,
        'p_reason': reason,
      },
    );
    return Map<String, dynamic>.from(result as Map);
  }

  static Future<Map<String, dynamic>> setSuspendedAdmin({
    required String customerUid,
    required bool isSuspended,
    required String reason,
  }) async {
    final result = await Supabase.instance.client.functions.invoke(
      'community-account-control',
      body: {
        'customer_uid': customerUid,
        'is_suspended': isSuspended,
        'reason': reason,
      },
    );
    if (result.data is! Map) {
      throw const FormatException('استجابة إدارة حالة الحساب غير صالحة');
    }
    return Map<String, dynamic>.from(result.data as Map);
  }
}

class CommunityAdminAuditEvent {
  final int id;
  final String adminUid;
  final String customerUid;
  final String action;
  final int? planId;
  final double? pointsAmount;
  final String reason;
  final DateTime? createdAt;

  const CommunityAdminAuditEvent({
    required this.id,
    required this.adminUid,
    required this.customerUid,
    required this.action,
    required this.planId,
    required this.pointsAmount,
    required this.reason,
    required this.createdAt,
  });

  factory CommunityAdminAuditEvent.fromJson(Map<String, dynamic> json) {
    return CommunityAdminAuditEvent(
      id: (json['id'] as num?)?.toInt() ?? 0,
      adminUid: json['admin_uid']?.toString() ?? '',
      customerUid: json['customer_uid']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      planId: (json['plan_id'] as num?)?.toInt(),
      pointsAmount: (json['points_amount'] as num?)?.toDouble(),
      reason: json['reason']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  static Future<List<CommunityAdminAuditEvent>> fetchAdminEvents() async {
    final result = await Supabase.instance.client.rpc(
      'fn_admin_list_community_audit',
    );
    if (result is! List) {
      throw const FormatException('استجابة سجل الإدارة غير صالحة');
    }
    return result
        .map(
          (row) => CommunityAdminAuditEvent.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
  }
}
