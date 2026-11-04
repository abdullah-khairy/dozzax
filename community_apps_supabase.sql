-- ==============================================================================
-- DOZZAX: نظام مشاركة البرامج بالنقاط (Community Apps & Secure Ledger System)
-- نظام بنكي صارم للنقاط مع دورة حياة الـ 15 يوماً وفحص الآدمن والمواظبة اليومية
-- ==============================================================================

-- 1. جدول المحافظ البنكية (Bank Wallets)
CREATE TABLE IF NOT EXISTS user_wallets (
  uid TEXT PRIMARY KEY,
  available_points NUMERIC(10, 2) DEFAULT 0.0,  -- رصيد ابتدائي 0 (لا يحصل على نقاط إلا بالعمل أو الشراء)
  reserved_points NUMERIC(10, 2) DEFAULT 0.0,   -- رصيد الجميلات المحجوزة للمستخدمين المقبولين
  total_earned NUMERIC(10, 2) DEFAULT 0.0,      -- مجموع الجميلات المكتسبة
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. جدول سجل المعاملات البنكية غير القابل للتعديل (Ledger Transactions)
CREATE TABLE IF NOT EXISTS point_transactions (
  id BIGSERIAL PRIMARY KEY,
  user_uid TEXT NOT NULL,
  amount NUMERIC(10, 2) NOT NULL,
  type TEXT NOT NULL, -- 'INITIAL_BONUS', 'HOLD_RESERVE', 'RELEASE_RESERVE', 'TRANSFER_OUT', 'TRANSFER_IN', 'ADMIN_ADJUST'
  app_id BIGINT,
  member_id BIGINT,
  note TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. جدول البرامج المجتمعية (Community Apps)
CREATE TABLE IF NOT EXISTS community_apps (
  id BIGSERIAL PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  app_name TEXT NOT NULL,
  description TEXT NOT NULL,
  play_store_url TEXT NOT NULL,
  test_url TEXT DEFAULT '',
  owner_uid TEXT NOT NULL,
  owner_name TEXT DEFAULT '',
  status TEXT DEFAULT 'pending_admin', -- 'pending_admin', 'approved', 'rejected', 'completed', 'archived'
  rejection_reason TEXT,
  accepted_members_count INT DEFAULT 0,
  is_batch_started BOOLEAN DEFAULT FALSE, -- يبدأ عند اكتمال 15 مستخدم مقبول
  batch_started_at TIMESTAMPTZ,
  is_live_confirmed BOOLEAN DEFAULT FALSE,
  admin_notes TEXT,
  is_active BOOLEAN DEFAULT TRUE
);

-- ضمان وجود كافة الأعمدة في حال كان الجدول منشأ مسبقاً في Supabase
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS app_name TEXT DEFAULT '';
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS description TEXT DEFAULT '';
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS play_store_url TEXT DEFAULT '';
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS test_url TEXT DEFAULT '';
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS owner_uid TEXT DEFAULT '';
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS owner_name TEXT DEFAULT '';
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'pending_admin';
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS rejection_reason TEXT;
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS accepted_members_count INT DEFAULT 0;
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS is_batch_started BOOLEAN DEFAULT FALSE;
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS batch_started_at TIMESTAMPTZ;
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS is_live_confirmed BOOLEAN DEFAULT FALSE;
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS admin_notes TEXT;
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;
ALTER TABLE community_apps ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();

-- 4. جدول طلبات الانضمام (Join Requests)
CREATE TABLE IF NOT EXISTS join_requests (
  id BIGSERIAL PRIMARY KEY,
  app_id BIGINT REFERENCES community_apps(id) ON DELETE CASCADE,
  requester_uid TEXT NOT NULL,
  requester_name TEXT DEFAULT '',
  owner_uid TEXT NOT NULL,
  status TEXT DEFAULT 'pending', -- 'pending', 'approved', 'rejected', 'cancelled'
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(app_id, requester_uid)
);

-- 5. جدول أعضاء ومختبري البرنامج (App Members & 15-Day Testers)
CREATE TABLE IF NOT EXISTS app_members (
  id BIGSERIAL PRIMARY KEY,
  app_id BIGINT REFERENCES community_apps(id) ON DELETE CASCADE,
  member_uid TEXT NOT NULL,
  member_name TEXT DEFAULT '',
  status TEXT DEFAULT 'active', -- 'active', 'dropped', 'completed'
  drop_reason TEXT,
  days_completed INT DEFAULT 0,  -- عدد الأيام المكتملة (الهدف: 15 يوم)
  last_logged_date DATE,
  session_active BOOLEAN DEFAULT FALSE,
  current_session_start TIMESTAMPTZ,
  point_awarded BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(app_id, member_uid)
);

ALTER TABLE app_members ADD COLUMN IF NOT EXISTS member_name TEXT DEFAULT '';
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'active';
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS drop_reason TEXT;
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS days_completed INT DEFAULT 0;
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS last_logged_date DATE;
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS session_active BOOLEAN DEFAULT FALSE;
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS current_session_start TIMESTAMPTZ;
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS point_awarded BOOLEAN DEFAULT FALSE;
ALTER TABLE app_members ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();


-- 6. جدول سجلات الاستخدام اليومية (Daily Usage Logs)
CREATE TABLE IF NOT EXISTS daily_usage_logs (
  id BIGSERIAL PRIMARY KEY,
  member_id BIGINT REFERENCES app_members(id) ON DELETE CASCADE,
  app_id BIGINT REFERENCES community_apps(id) ON DELETE CASCADE,
  member_uid TEXT NOT NULL,
  day_number INT NOT NULL,
  log_date DATE NOT NULL,
  started_at TIMESTAMPTZ NOT NULL,
  ended_at TIMESTAMPTZ,
  is_completed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. جدول الإشعارات (App Notifications)
CREATE TABLE IF NOT EXISTS app_notifications (
  id BIGSERIAL PRIMARY KEY,
  recipient_uid TEXT NOT NULL, -- UID المستخدم أو 'ADMIN' لإشعارات الإدارة العامة
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT NOT NULL, -- 'app_submitted', 'app_approved', 'app_rejected', 'join_request', 'join_approved', 'join_rejected', 'batch_started', 'dropped_missing_day', 'fifteen_days_completed', 'point_awarded'
  reference_app_id BIGINT,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- دوال النظام المالي والمنطقي الصارم (Postgres Security Definer Functions)
-- ==============================================================================

-- 1. دالة جلب أو إنشاء محفظة المستخدم برصيد ابتدائي آمن
CREATE OR REPLACE FUNCTION fn_get_or_create_wallet(p_uid TEXT)
RETURNS JSON AS $$
DECLARE
  v_wallet RECORD;
BEGIN
  IF p_uid IS NULL OR length(btrim(p_uid)) = 0 THEN
    RAISE EXCEPTION 'معرف الحساب غير صالح';
  END IF;
  IF auth.role() <> 'service_role'
     AND p_uid IS DISTINCT FROM auth.uid()::TEXT THEN
    RAISE EXCEPTION 'غير مصرح لك بالوصول إلى محفظة مستخدم آخر';
  END IF;

  SELECT * INTO v_wallet FROM user_wallets WHERE uid = p_uid;
  IF NOT FOUND THEN
    INSERT INTO user_wallets (uid, available_points, reserved_points, total_earned)
    VALUES (p_uid, 0.0, 0.0, 0.0)
    RETURNING * INTO v_wallet;
  END IF;

  RETURN json_build_object(
    'uid', v_wallet.uid,
    'available_points', v_wallet.available_points,
    'reserved_points', v_wallet.reserved_points,
    'total_earned', v_wallet.total_earned
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- 2. دالة إضافة برنامج مجتمعي جديد بواسطة المستخدم (تمنع التعديل اللاحق وترسل إشعاراً للآدمن)
CREATE OR REPLACE FUNCTION fn_submit_community_app(
  p_app_name TEXT,
  p_description TEXT,
  p_play_store_url TEXT,
  p_test_url TEXT,
  p_owner_name TEXT
)
RETURNS JSON AS $$
DECLARE
  v_uid TEXT;
  v_new_id BIGINT;
BEGIN
  v_uid := auth.uid()::TEXT;
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'يجب تسجيل الدخول أولاً';
  END IF;

  -- إنشاء المحفظة إن لم تكن موجودة
  PERFORM fn_get_or_create_wallet(v_uid);

  INSERT INTO community_apps (
    app_name, description, play_store_url, test_url, owner_uid, owner_name, status
  ) VALUES (
    p_app_name, p_description, p_play_store_url, COALESCE(p_test_url, ''), v_uid, p_owner_name, 'pending_admin'
  ) RETURNING id INTO v_new_id;

  -- إرسال إشعار للآدمن
  INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
  VALUES (
    'ADMIN',
    'طلب برنامج جديد للمراجعة',
    'أضاف ' || p_owner_name || ' برنامجاً جديداً بعنوان: ' || p_app_name || ' بانتظار موافقتك للنشر.',
    'app_submitted',
    v_new_id
  );

  RETURN json_build_object('success', TRUE, 'app_id', v_new_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- 3. دالة مراجعة الآدمن للبرنامج (قبول أو رفض)
CREATE OR REPLACE FUNCTION fn_admin_review_app(
  p_app_id BIGINT,
  p_action TEXT, -- 'approve' OR 'reject'
  p_rejection_reason TEXT DEFAULT ''
)
RETURNS JSON AS $$
DECLARE
  v_app RECORD;
  v_is_admin BOOLEAN := FALSE;
BEGIN
  SELECT admin INTO v_is_admin
  FROM programmer
  WHERE uid::TEXT = auth.uid()::TEXT;
  IF v_is_admin IS NOT TRUE THEN
    RAISE EXCEPTION 'غير مصرح لك بمراجعة البرامج';
  END IF;
  IF p_action NOT IN ('approve', 'reject') THEN
    RAISE EXCEPTION 'إجراء مراجعة البرنامج غير صالح';
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = p_app_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'البرنامج غير موجود';
  END IF;

  IF p_action = 'approve' THEN
    UPDATE community_apps
    SET status = 'approved', rejection_reason = NULL
    WHERE id = p_app_id;

    INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
    VALUES (
      v_app.owner_uid,
      'تهانينا! تمت الموافقة على برنامجك',
      'تم اعتماد برنامجك (' || v_app.app_name || ') من قبل الإدارة وأصبح متاحاً الآن لتقديم المستخدمين عليه.',
      'app_approved',
      p_app_id
    );
  ELSE
    UPDATE community_apps
    SET status = 'rejected', rejection_reason = p_rejection_reason
    WHERE id = p_app_id;

    INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
    VALUES (
      v_app.owner_uid,
      'تم رفض نشر البرنامج',
      'نعتذر، تم رفض برنامجك (' || v_app.app_name || '). السبب: ' || COALESCE(p_rejection_reason, 'مخالفة الشروط'),
      'app_rejected',
      p_app_id
    );
  END IF;

  RETURN json_build_object('success', TRUE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
REVOKE ALL ON FUNCTION fn_admin_review_app(BIGINT, TEXT, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION fn_admin_review_app(BIGINT, TEXT, TEXT)
  TO authenticated;

-- 4. دالة تقديم طلب انضمام للبرنامج
CREATE OR REPLACE FUNCTION fn_apply_for_app(
  p_app_id BIGINT,
  p_requester_name TEXT
)
RETURNS JSON AS $$
DECLARE
  v_uid TEXT;
  v_app RECORD;
  v_existing RECORD;
BEGIN
  v_uid := auth.uid()::TEXT;
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'يجب تسجيل الدخول';
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = p_app_id AND is_active = TRUE;
  IF NOT FOUND OR v_app.status != 'approved' THEN
    RAISE EXCEPTION 'هذا البرنامج غير متاح حالياً للتقديم';
  END IF;

  IF v_app.owner_uid = v_uid THEN
    RAISE EXCEPTION 'لا يمكنك الانضمام لبرنامجك الخاص';
  END IF;

  IF v_app.accepted_members_count >= 100 THEN
    RAISE EXCEPTION 'اكتمل الحد الأقصى للمستخدمين (100 مستخدم)';
  END IF;

  -- التحقق من عدم التقديم المسبق
  SELECT * INTO v_existing FROM join_requests WHERE app_id = p_app_id AND requester_uid = v_uid;
  IF FOUND THEN
    RETURN json_build_object('success', FALSE, 'message', 'سبق لك إرسال طلب لهذا البرنامج');
  END IF;

  INSERT INTO join_requests (app_id, requester_uid, requester_name, owner_uid, status)
  VALUES (p_app_id, v_uid, p_requester_name, v_app.owner_uid, 'pending');

  -- إرسال إشعار لصاحب البرنامج
  INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
  VALUES (
    v_app.owner_uid,
    'طلب انضمام جديد لبرنامجك',
    'قدّم ' || p_requester_name || ' طلباً لتجربة واستخدام برنامجك (' || v_app.app_name || '). يمكنك قبوله أو رفضه من تاب الطلبات.',
    'join_request',
    p_app_id
  );

  RETURN json_build_object('success', TRUE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. دالة قبول صاحب البرنامج للمستخدم مع فحص الرصيد وحجز الجميلة (Hold Escrow)
CREATE OR REPLACE FUNCTION fn_owner_accept_member(p_request_id BIGINT)
RETURNS JSON AS $$
DECLARE
  v_req RECORD;
  v_app RECORD;
  v_wallet RECORD;
  v_member_id BIGINT;
  v_new_accepted_count INT;
BEGIN
  SELECT * INTO v_req FROM join_requests WHERE id = p_request_id FOR UPDATE;
  IF NOT FOUND OR v_req.status != 'pending' THEN
    RETURN json_build_object('success', FALSE, 'message', 'الطلب غير متاح أو تمت معالجته سابقاً');
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = v_req.app_id FOR UPDATE;
  IF auth.uid()::TEXT IS DISTINCT FROM v_app.owner_uid
     OR v_req.owner_uid IS DISTINCT FROM v_app.owner_uid THEN
    RAISE EXCEPTION 'غير مصرح لك بإدارة طلبات هذا البرنامج';
  END IF;

  -- فحص محفظة صاحب البرنامج
  PERFORM fn_get_or_create_wallet(v_req.owner_uid);
  SELECT * INTO v_wallet FROM user_wallets WHERE uid = v_req.owner_uid FOR UPDATE;

  IF v_wallet.available_points < 1.0 THEN
    RETURN json_build_object(
      'success', FALSE,
      'code', 'INSUFFICIENT_FUNDS',
      'message', 'نفذت الجميلات لديك! لا يمكنك قبول مستخدم جديد حتى تكسب أو تشحن جميلات.'
    );
  END IF;

  -- حجز الجميلة في المحفظة (Bank Escrow)
  UPDATE user_wallets
  SET available_points = available_points - 1.0,
      reserved_points = reserved_points + 1.0,
      updated_at = NOW()
  WHERE uid = v_req.owner_uid;

  INSERT INTO point_transactions (user_uid, amount, type, app_id, note)
  VALUES (v_req.owner_uid, -1.0, 'HOLD_RESERVE', v_app.id, 'حجز جميلة للمستخدم ' || v_req.requester_name || ' على برنامج ' || v_app.app_name);

  -- إنشاء العضوية وتحديث الطلب
  INSERT INTO app_members (app_id, member_uid, member_name, status, days_completed)
  VALUES (v_req.app_id, v_req.requester_uid, v_req.requester_name, 'active', 0)
  RETURNING id INTO v_member_id;

  UPDATE join_requests SET status = 'approved' WHERE id = p_request_id;

  UPDATE community_apps
  SET accepted_members_count = accepted_members_count + 1
  WHERE id = v_app.id
  RETURNING accepted_members_count INTO v_new_accepted_count;

  -- فحص وصول العدد إلى 15 مستخدم لبدء مرحلة الـ 15 يوماً
  IF v_new_accepted_count >= 15 AND v_app.is_batch_started = FALSE THEN
    UPDATE community_apps
    SET is_batch_started = TRUE, batch_started_at = NOW()
    WHERE id = v_app.id;

    -- إشعار لصاحب البرنامج بانطلاق فترة الاختبار
    INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
    VALUES (
      v_app.owner_uid,
      '🚀 انطلقت مرحلة الـ 15 يوماً لبرنامجك!',
      'اكتمل 15 مستخدماً مقبولاً في (' || v_app.app_name || ')! بدأ الآن عداد الأيام الـ 15 لجميع المستخدمين.',
      'batch_started',
      v_app.id
    );
  END IF;

  -- إشعار للمستخدم بالقبول وإتاحة الروابط
  INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
  VALUES (
    v_req.requester_uid,
    'تم قبولك في برنامج ' || v_app.app_name,
    'وافق صاحب البرنامج على انضمامك وتم حجز جميلة لك! يمكنك الآن فتح روابط البرنامج وبدء جلسة الاستخدام اليومي.',
    'join_approved',
    v_app.id
  );

  RETURN json_build_object('success', TRUE, 'member_id', v_member_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 6. دالة رفض صاحب البرنامج للمستخدم
CREATE OR REPLACE FUNCTION fn_owner_reject_member(p_request_id BIGINT)
RETURNS JSON AS $$
DECLARE
  v_req RECORD;
BEGIN
  SELECT * INTO v_req FROM join_requests WHERE id = p_request_id FOR UPDATE;
  IF NOT FOUND THEN
    RETURN json_build_object('success', FALSE, 'message', 'الطلب غير موجود');
  END IF;

  IF auth.uid()::TEXT IS DISTINCT FROM v_req.owner_uid THEN
    RAISE EXCEPTION 'غير مصرح لك بإدارة طلبات هذا البرنامج';
  END IF;

  UPDATE join_requests SET status = 'rejected' WHERE id = p_request_id;

  INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
  VALUES (
    v_req.requester_uid,
    'تحديث بخصوص طلب الانضمام',
    'نعتذر، لم تتم الموافقة على طلبك في البرنامج.',
    'join_rejected',
    v_req.app_id
  );

  RETURN json_build_object('success', TRUE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 7. دالة بدء جلسة الاستخدام اليومي للمستخدم
CREATE OR REPLACE FUNCTION fn_member_start_daily_session(p_member_id BIGINT)
RETURNS JSON AS $$
DECLARE
  v_member RECORD;
  v_app RECORD;
  v_today DATE := CURRENT_DATE;
BEGIN
  SELECT * INTO v_member FROM app_members WHERE id = p_member_id FOR UPDATE;
  IF NOT FOUND OR v_member.status != 'active' THEN
    RETURN json_build_object('success', FALSE, 'message', 'العضوية غير نشطة');
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = v_member.app_id;
  IF v_app.is_batch_started = FALSE THEN
    RETURN json_build_object('success', FALSE, 'message', 'لم تبدأ مرحلة الـ 15 يوماً بعد، بانتظار اكتمال 15 مستخدماً مقبولاً');
  END IF;

  -- التحقق هل سجل اليوم بالفعل
  IF v_member.last_logged_date = v_today THEN
    RETURN json_build_object('success', FALSE, 'message', 'لقد سجلت وأكملت استخدامك اليوم بالفعل!');
  END IF;

  IF v_member.session_active = TRUE THEN
    RETURN json_build_object('success', FALSE, 'message', 'جلستك مفتوحة بالفعل، يرجى تأكيد الإنهاء عند الانتهاء');
  END IF;

  -- فحص هل تخطى يوماً سابقاً
  IF v_member.last_logged_date IS NOT NULL AND (v_today - v_member.last_logged_date) > 1 THEN
    -- تخطى يوماً كاملاً دون استخدام -> استبعاد فوري وفك الحجز
    UPDATE app_members
    SET status = 'dropped', drop_reason = 'تم الاستبعاد بسبب تخطي يوم دون استخدام'
    WHERE id = p_member_id;

    UPDATE user_wallets
    SET available_points = available_points + 1.0,
        reserved_points = GREATEST(0.0, reserved_points - 1.0),
        updated_at = NOW()
    WHERE uid = v_app.owner_uid;

    INSERT INTO point_transactions (user_uid, amount, type, app_id, member_id, note)
    VALUES (v_app.owner_uid, 1.0, 'RELEASE_RESERVE', v_app.id, p_member_id, 'استعادة جميلة محجوزة لاستبعاد المستخدم لتخطيه يوماً');

    INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
    VALUES (
      v_member.member_uid,
      'تم استبعادك من البرنامج',
      'لقد تخطيت يوماً كاملاً دون استخدام برنامج (' || v_app.app_name || ')، وحسب الشروط تم استبعادك وفك حجز الجميلة.',
      'dropped_missing_day',
      v_app.id
    );

    RETURN json_build_object('success', FALSE, 'code', 'DROPPED', 'message', 'للأسف تخطيت يوماً دون استخدام، وتم استبعادك من البرنامج.');
  END IF;

  -- بدء الجلسة
  UPDATE app_members
  SET session_active = TRUE, current_session_start = NOW()
  WHERE id = p_member_id;

  INSERT INTO daily_usage_logs (member_id, app_id, member_uid, day_number, log_date, started_at)
  VALUES (p_member_id, v_member.app_id, v_member.member_uid, v_member.days_completed + 1, v_today, NOW());

  RETURN json_build_object('success', TRUE, 'message', 'تم بدء جلسة الاستخدام اليومي بنجاح');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 8. دالة تأكيد إنهاء جلسة الاستخدام اليومي للمستخدم
CREATE OR REPLACE FUNCTION fn_member_end_daily_session(p_member_id BIGINT)
RETURNS JSON AS $$
DECLARE
  v_member RECORD;
  v_app RECORD;
  v_new_days INT;
  v_session_started_at TIMESTAMPTZ;
BEGIN
  SELECT * INTO v_member FROM app_members WHERE id = p_member_id;
  IF NOT FOUND OR v_member.session_active = FALSE THEN
    RETURN json_build_object('success', FALSE, 'message', 'لا توجد جلسة نشطة لتأكيد إنهائها');
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = v_member.app_id;

  v_new_days := v_member.days_completed + 1;

  SELECT started_at INTO v_session_started_at
  FROM daily_usage_logs
  WHERE member_id = p_member_id
    AND log_date = CURRENT_DATE
    AND is_completed IS FALSE
  ORDER BY id DESC
  LIMIT 1
  FOR UPDATE;
  IF NOT FOUND OR v_session_started_at > NOW() - INTERVAL '1 minute' THEN
    RAISE EXCEPTION 'يجب إكمال دقيقة استخدام فعلية على الأقل قبل إنهاء الجلسة';
  END IF;

  -- تحديث السجل اليومي
  UPDATE daily_usage_logs
  SET ended_at = NOW(), is_completed = TRUE
  WHERE member_id = p_member_id AND log_date = CURRENT_DATE;

  -- تحديث العضو
  UPDATE app_members
  SET session_active = FALSE,
      days_completed = v_new_days,
      last_logged_date = CURRENT_DATE,
      status = CASE WHEN v_new_days >= 15 THEN 'completed' ELSE 'active' END
  WHERE id = p_member_id;

  -- إذا أكمل 15 يوماً بالكامل
  IF v_new_days >= 15 THEN
    -- إشعار لصاحب البرنامج وللآدمن
    INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
    VALUES (
      v_app.owner_uid,
      '🎉 أكمل مستخدم 15 يوماً!',
      'أكمل ' || v_member.member_name || ' مدة 15 يوماً كاملة من الاستخدام في (' || v_app.app_name || '). يرجى فحص هل البرنامج لايف وتأكيد منح الجميلة.',
      'fifteen_days_completed',
      v_app.id
    );

    INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
    VALUES (
      'ADMIN',
      'فحص اكتمال برنامج (لايف المتجر)',
      'أكمل مختبر 15 يوماً في برنامج (' || v_app.app_name || '). يرجى التحقق من حصول البرنامج على لايف.',
      'fifteen_days_completed',
      v_app.id
    );
  END IF;

  RETURN json_build_object(
    'success', TRUE,
    'days_completed', v_new_days,
    'is_completed', (v_new_days >= 15),
    'message', 'تم تأكيد إنهاء استخدام اليوم بنجاح!'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 9. دالة منح الجميلة للمستخدم (تُستدعى من قبل صاحب البرنامج أو الآدمن بعد 15 يوماً)
CREATE OR REPLACE FUNCTION fn_award_point_to_member(p_member_id BIGINT)
RETURNS JSON AS $$
DECLARE
  v_member RECORD;
  v_app RECORD;
  v_caller TEXT;
  v_is_admin BOOLEAN := FALSE;
BEGIN
  v_caller := auth.uid()::TEXT;
  SELECT * INTO v_member FROM app_members WHERE id = p_member_id;
  IF NOT FOUND THEN
    RETURN json_build_object('success', FALSE, 'message', 'العضو غير موجود');
  END IF;

  IF v_member.point_awarded = TRUE THEN
    RETURN json_build_object('success', FALSE, 'message', 'تم منح الجميلة لهذا المستخدم مسبقاً');
  END IF;
  IF v_member.days_completed < 15 OR v_member.status <> 'completed' THEN
    RAISE EXCEPTION 'لا يمكن منح الجميلة قبل إكمال 15 يوماً';
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = v_member.app_id;

  -- فحص الصلاحية: هل المستدعي هو صاحب البرنامج أم الآدمن؟
  SELECT admin INTO v_is_admin FROM programmer WHERE uid = v_caller;
  IF v_caller != v_app.owner_uid AND (v_is_admin IS NOT TRUE) THEN
    RETURN json_build_object('success', FALSE, 'message', 'غير مصرح لك بمنح الجميلة');
  END IF;

  -- تحويل الجميلة رسمياً (نقل ملكية النقاط بنكياً)
  -- 1. خصم من محجوز المالك
  UPDATE user_wallets
  SET reserved_points = reserved_points - 1.0,
      updated_at = NOW()
  WHERE uid = v_app.owner_uid AND reserved_points >= 1.0;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'لا توجد جميلة محجوزة لهذا العضو؛ تعذر صرف المكافأة';
  END IF;

  INSERT INTO point_transactions (user_uid, amount, type, app_id, member_id, note)
  VALUES (v_app.owner_uid, -1.0, 'TRANSFER_OUT', v_app.id, p_member_id, 'تسليم جميلة للمستخدم ' || v_member.member_name);

  -- 2. إضافة إلى رصيد المستخدم الفائز
  INSERT INTO user_wallets (uid, available_points, reserved_points, total_earned)
  VALUES (v_member.member_uid, 0.0, 0.0, 0.0)
  ON CONFLICT (uid) DO NOTHING;
  UPDATE user_wallets
  SET available_points = available_points + 1.0,
      total_earned = total_earned + 1.0,
      updated_at = NOW()
  WHERE uid = v_member.member_uid;

  INSERT INTO point_transactions (user_uid, amount, type, app_id, member_id, note)
  VALUES (v_member.member_uid, 1.0, 'TRANSFER_IN', v_app.id, p_member_id, 'جميلة مكتسبة عن إتمام اختبار ' || v_app.app_name);

  UPDATE app_members
  SET point_awarded = TRUE, status = 'completed'
  WHERE id = p_member_id
    AND point_awarded IS FALSE
    AND days_completed >= 15
    AND status = 'completed';
  IF NOT FOUND THEN
    RAISE EXCEPTION 'تمت معالجة مكافأة هذا العضو بالفعل';
  END IF;

  INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
  VALUES (
    v_member.member_uid,
    '🌟 استلمت جميلة كاملة!',
    'مبروك! تمت الموافقة على منحك جميلة كاملة لالتزامك 15 يوماً في برنامج (' || v_app.app_name || '). أضيفت لمحفظتك الآن.',
    'point_awarded',
    v_app.id
  );

  RETURN json_build_object('success', TRUE, 'message', 'تم تسليم الجميلة للمستخدم بنجاح!');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 10. دالة اعتذار أو استبعاد عضو مع فك حجز الجميلة
CREATE OR REPLACE FUNCTION fn_leave_or_drop_member(p_member_id BIGINT, p_reason TEXT DEFAULT 'اعتذار من المستخدم')
RETURNS JSON AS $$
DECLARE
  v_member RECORD;
  v_app RECORD;
BEGIN
  SELECT * INTO v_member FROM app_members WHERE id = p_member_id FOR UPDATE;
  IF NOT FOUND OR v_member.status != 'active' THEN
    RETURN json_build_object('success', FALSE, 'message', 'العضوية غير موجودة أو غير نشطة');
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = v_member.app_id;

  IF auth.uid()::TEXT IS DISTINCT FROM v_member.member_uid
     AND auth.uid()::TEXT IS DISTINCT FROM v_app.owner_uid
     AND COALESCE((
       SELECT admin FROM programmer WHERE uid::TEXT = auth.uid()::TEXT
     ), FALSE) IS NOT TRUE THEN
    RAISE EXCEPTION 'غير مصرح لك بإنهاء هذه العضوية';
  END IF;

  UPDATE app_members
  SET status = 'dropped', drop_reason = p_reason
  WHERE id = p_member_id;

  -- فك الحجز وإرجاع الجميلة للمالك
  UPDATE user_wallets
  SET available_points = available_points + 1.0,
      reserved_points = reserved_points - 1.0,
      updated_at = NOW()
  WHERE uid = v_app.owner_uid AND reserved_points >= 1.0;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'لا توجد جميلة محجوزة يمكن إرجاعها';
  END IF;

  INSERT INTO point_transactions (user_uid, amount, type, app_id, member_id, note)
  VALUES (v_app.owner_uid, 1.0, 'RELEASE_RESERVE', v_app.id, p_member_id, 'فك حجز جميلة بسبب: ' || p_reason);

  RETURN json_build_object('success', TRUE, 'message', 'تم فك حجز الجميلة وإعادتها لصاحب البرنامج');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 8. جدول ملاحظات وبلاغات المستخدمين لصاحب البرنامج (App Feedback & Bug Reports)
CREATE TABLE IF NOT EXISTS app_feedback (
  id BIGSERIAL PRIMARY KEY,
  app_id BIGINT REFERENCES community_apps(id) ON DELETE CASCADE,
  sender_uid TEXT NOT NULL,
  sender_name TEXT DEFAULT '',
  owner_uid TEXT NOT NULL,
  feedback_type TEXT DEFAULT 'bug', -- 'bug' (مشكلة), 'suggestion' (اقتراح), 'praise' (انطباع إيجابي), 'other' (أخرى)
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  owner_reply TEXT,
  status TEXT DEFAULT 'pending', -- 'pending', 'resolved'
  created_at TIMESTAMPTZ DEFAULT NOW(),
  replied_at TIMESTAMPTZ
);

-- دالة إرسال ملاحظة لصاحب البرنامج
CREATE OR REPLACE FUNCTION fn_send_app_feedback(
  p_app_id BIGINT,
  p_feedback_type TEXT,
  p_title TEXT,
  p_message TEXT,
  p_sender_name TEXT
)
RETURNS JSON AS $$
DECLARE
  v_app RECORD;
  v_uid TEXT;
  v_feedback_id BIGINT;
BEGIN
  v_uid := auth.uid()::TEXT;
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'يجب تسجيل الدخول';
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = p_app_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'البرنامج غير موجود';
  END IF;

  INSERT INTO app_feedback (app_id, sender_uid, sender_name, owner_uid, feedback_type, title, message)
  VALUES (p_app_id, v_uid, p_sender_name, v_app.owner_uid, p_feedback_type, p_title, p_message)
  RETURNING id INTO v_feedback_id;

  -- إشعار لصاحب البرنامج
  INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
  VALUES (
    v_app.owner_uid,
    '💬 ملاحظة جديدة من مستخدم حول برنامجك',
    'أرسل ' || p_sender_name || ' ملاحظة بعنوان (' || p_title || ') بخصوص برنامج (' || v_app.app_name || '). تفقد تاب برامجي للاطلاع والرد.',
    'app_feedback',
    p_app_id
  );

  RETURN json_build_object('success', TRUE, 'feedback_id', v_feedback_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- دالة رد صاحب البرنامج على الملاحظة
CREATE OR REPLACE FUNCTION fn_reply_app_feedback(
  p_feedback_id BIGINT,
  p_reply TEXT
)
RETURNS JSON AS $$
DECLARE
  v_fb RECORD;
  v_app RECORD;
BEGIN
  SELECT * INTO v_fb FROM app_feedback WHERE id = p_feedback_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'الملاحظة غير موجودة';
  END IF;

  SELECT * INTO v_app FROM community_apps WHERE id = v_fb.app_id;

  UPDATE app_feedback
  SET owner_reply = p_reply, status = 'resolved', replied_at = NOW()
  WHERE id = p_feedback_id;

  -- إشعار للمستخدم بالرد
  INSERT INTO app_notifications (recipient_uid, title, message, type, reference_app_id)
  VALUES (
    v_fb.sender_uid,
    'رد مطور برنامج ' || v_app.app_name,
    'قام مطور البرنامج بالرد على ملاحظتك (' || v_fb.title || '): "' || p_reply || '"',
    'feedback_reply',
    v_fb.app_id
  );

  RETURN json_build_object('success', TRUE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ==============================================================================
-- الأمان والصلاحيات (Row Level Security - RLS)
-- ==============================================================================

ALTER TABLE user_wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE point_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE community_apps ENABLE ROW LEVEL SECURITY;
ALTER TABLE join_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_usage_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_feedback ENABLE ROW LEVEL SECURITY;

-- 1. المحفظة والمعاملات: قراءة للمالك فقط، والتعديل حصراً عبر الـ RPC functions
DROP POLICY IF EXISTS "Wallet read own" ON user_wallets;
CREATE POLICY "Wallet read own" ON user_wallets FOR SELECT USING (auth.uid()::TEXT = uid);

DROP POLICY IF EXISTS "Transactions read own" ON point_transactions;
CREATE POLICY "Transactions read own" ON point_transactions FOR SELECT USING (auth.uid()::TEXT = user_uid);

-- 2. البرامج: قراءة للجميع، والتعديل المباشر ممنوع لضمان عدم تلاعب صاحب البرنامج بالرابط
DROP POLICY IF EXISTS "Apps public read" ON community_apps;
CREATE POLICY "Apps public read" ON community_apps FOR SELECT USING (TRUE);

-- 3. طلبات الانضمام:
DROP POLICY IF EXISTS "Requests read" ON join_requests;
CREATE POLICY "Requests read" ON join_requests FOR SELECT
USING (auth.uid()::TEXT = requester_uid OR auth.uid()::TEXT = owner_uid);

-- 4. الأعضاء وسجلات الاستخدام:
DROP POLICY IF EXISTS "Members read" ON app_members;
CREATE POLICY "Members read" ON app_members FOR SELECT USING (TRUE);

DROP POLICY IF EXISTS "Daily logs read" ON daily_usage_logs;
CREATE POLICY "Daily logs read" ON daily_usage_logs FOR SELECT USING (TRUE);

-- 5. الإشعارات:
DROP POLICY IF EXISTS "Notifications read own or admin" ON app_notifications;
CREATE POLICY "Notifications read own or admin" ON app_notifications FOR SELECT
USING (
  recipient_uid = auth.uid()::TEXT
  OR recipient_uid = 'ADMIN'
);

DROP POLICY IF EXISTS "Notifications update own or admin" ON app_notifications;
CREATE POLICY "Notifications update own or admin" ON app_notifications FOR UPDATE
USING (
  recipient_uid = auth.uid()::TEXT
  OR recipient_uid = 'ADMIN'
);

-- 6. الملاحظات وبلاغات الأخطاء:
DROP POLICY IF EXISTS "Feedback read" ON app_feedback;
CREATE POLICY "Feedback read" ON app_feedback FOR SELECT
USING (sender_uid = auth.uid()::TEXT OR owner_uid = auth.uid()::TEXT);

-- ==============================================================================
-- 8. باقات الجميلات (Jamila Pricing Plans)
-- ==============================================================================

-- جدول باقات تسعير الجميلات
CREATE TABLE IF NOT EXISTS jamila_pricing_plans (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT DEFAULT '',
  price_usd NUMERIC(10, 2) NOT NULL,
  points_amount NUMERIC(10, 2) NOT NULL,
  badge_text TEXT DEFAULT '',
  is_popular BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  display_order INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- زرع بيانات باقات افتراضية إذا لم تكن موجودة
UPDATE jamila_pricing_plans
SET title = 'باقة البداية (5 جمايل)'
WHERE title = 'باقة التجربة (5 جمايل)';

INSERT INTO jamila_pricing_plans (title, description, price_usd, points_amount, badge_text, is_popular, is_active, display_order)
SELECT 'باقة البداية (5 جمايل)', 'تكفي لقبول 5 مختبرين لتطبيقك', 4.99, 5.0, '', FALSE, TRUE, 1
WHERE NOT EXISTS (SELECT 1 FROM jamila_pricing_plans WHERE title LIKE '%باقة البداية%');

INSERT INTO jamila_pricing_plans (title, description, price_usd, points_amount, badge_text, is_popular, is_active, display_order)
SELECT 'باقة المطورين الأساسية (15 جميلة)', 'تكفي لتغطية متطلبات متجر Play بالكامل (15 مختبراً لمدة 15 يوماً)', 12.99, 15.0, 'الأكثر طلباً ⭐', TRUE, TRUE, 2
WHERE NOT EXISTS (SELECT 1 FROM jamila_pricing_plans WHERE title LIKE '%باقة المطورين الأساسية%');

INSERT INTO jamila_pricing_plans (title, description, price_usd, points_amount, badge_text, is_popular, is_active, display_order)
SELECT 'باقة الاستوديو المتقدم (35 جميلة)', 'تكفي لتغطية تطبيقين كاملين مع رصيد احتياطي إضافي', 27.99, 35.0, 'وفر 15% 🚀', FALSE, TRUE, 3
WHERE NOT EXISTS (SELECT 1 FROM jamila_pricing_plans WHERE title LIKE '%باقة الاستوديو المتقدم%');

INSERT INTO jamila_pricing_plans (title, description, price_usd, points_amount, badge_text, is_popular, is_active, display_order)
SELECT 'باقة الشركات والوكالات (80 جميلة)', 'تكفي لـ 5 تطبيقات مع أولوية دعم وأعلى توفير', 59.99, 80.0, 'أكبر توفير 35% 🔥', FALSE, TRUE, 4
WHERE NOT EXISTS (SELECT 1 FROM jamila_pricing_plans WHERE title LIKE '%باقة الشركات والوكالات%');

-- RLS للباقات
ALTER TABLE jamila_pricing_plans ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Pricing plans public read" ON jamila_pricing_plans;
CREATE POLICY "Pricing plans public read" ON jamila_pricing_plans FOR SELECT USING (TRUE);

-- الدالة 11: حفظ أو تعديل باقة تسعير (للآدمن فقط)
CREATE OR REPLACE FUNCTION fn_admin_save_pricing_plan(
  p_id BIGINT,
  p_title TEXT,
  p_desc TEXT,
  p_price_usd NUMERIC,
  p_points_amount NUMERIC,
  p_badge TEXT,
  p_is_popular BOOLEAN,
  p_is_active BOOLEAN,
  p_display_order INT
)
RETURNS JSON AS $$
DECLARE
  v_plan_id BIGINT;
  v_caller TEXT := auth.uid()::TEXT;
  v_is_admin BOOLEAN := FALSE;
BEGIN
  SELECT admin INTO v_is_admin FROM programmer WHERE uid = v_caller;
  IF v_is_admin IS NOT TRUE THEN
    RAISE EXCEPTION 'غير مصرح لك بإدارة باقات الأسعار';
  END IF;

  IF p_price_usd IS NULL OR p_price_usd <= 0 OR p_points_amount IS NULL OR p_points_amount <= 0 THEN
    RAISE EXCEPTION 'يجب أن يكون سعر الباقة ورصيدها أكبر من صفر';
  END IF;

  IF p_id IS NULL OR p_id <= 0 THEN
    INSERT INTO jamila_pricing_plans (title, description, price_usd, points_amount, badge_text, is_popular, is_active, display_order)
    VALUES (p_title, p_desc, p_price_usd, p_points_amount, p_badge, p_is_popular, p_is_active, p_display_order)
    RETURNING id INTO v_plan_id;
  ELSE
    UPDATE jamila_pricing_plans
    SET title = p_title,
        description = p_desc,
        price_usd = p_price_usd,
        points_amount = p_points_amount,
        badge_text = p_badge,
        is_popular = p_is_popular,
        is_active = p_is_active,
        display_order = p_display_order
    WHERE id = p_id;
    v_plan_id := p_id;
  END IF;

  RETURN json_build_object('success', TRUE, 'plan_id', v_plan_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- الدالة 12: حذف باقة تسعير
CREATE OR REPLACE FUNCTION fn_admin_delete_pricing_plan(p_id BIGINT)
RETURNS JSON AS $$
DECLARE
  v_caller TEXT := auth.uid()::TEXT;
  v_is_admin BOOLEAN := FALSE;
BEGIN
  SELECT admin INTO v_is_admin FROM programmer WHERE uid = v_caller;
  IF v_is_admin IS NOT TRUE THEN
    RAISE EXCEPTION 'غير مصرح لك بإدارة باقات الأسعار';
  END IF;

  DELETE FROM jamila_pricing_plans WHERE id = p_id;
  RETURN json_build_object('success', TRUE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

REVOKE ALL ON FUNCTION fn_admin_save_pricing_plan(BIGINT, TEXT, TEXT, NUMERIC, NUMERIC, TEXT, BOOLEAN, BOOLEAN, INT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION fn_admin_save_pricing_plan(BIGINT, TEXT, TEXT, NUMERIC, NUMERIC, TEXT, BOOLEAN, BOOLEAN, INT) TO authenticated;
REVOKE ALL ON FUNCTION fn_admin_delete_pricing_plan(BIGINT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION fn_admin_delete_pricing_plan(BIGINT) TO authenticated;

-- تحديث وتنشيط كاش الجداول في PostgREST فوراً
NOTIFY pgrst, 'reload schema';
