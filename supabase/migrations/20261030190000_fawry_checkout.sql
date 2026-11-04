CREATE TABLE IF NOT EXISTS public.fawry_pending_orders (
  order_ref UUID PRIMARY KEY,
  merchant_ref_num TEXT NOT NULL UNIQUE
    CHECK (merchant_ref_num ~ '^[A-Za-z0-9]{10}$'),
  user_uid TEXT NOT NULL CHECK (length(btrim(user_uid)) > 0),
  plan_id BIGINT NOT NULL REFERENCES public.jamila_pricing_plans(id),
  amount_egp NUMERIC(10, 2) NOT NULL CHECK (amount_egp > 0),
  points_amount NUMERIC(10, 2) NOT NULL CHECK (points_amount > 0),
  currency TEXT NOT NULL DEFAULT 'EGP' CHECK (currency = 'EGP'),
  provider_reference_number TEXT UNIQUE,
  payment_status TEXT NOT NULL DEFAULT 'PENDING'
    CHECK (payment_status IN ('PENDING', 'COMPLETED', 'FAILED')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.fawry_pending_orders ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.fawry_pending_orders FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.fawry_pending_orders TO service_role;

CREATE TABLE IF NOT EXISTS public.fawry_verified_orders (
  transaction_id TEXT PRIMARY KEY CHECK (length(btrim(transaction_id)) > 0),
  order_ref UUID NOT NULL UNIQUE
    REFERENCES public.fawry_pending_orders(order_ref),
  merchant_ref_num TEXT NOT NULL UNIQUE
    CHECK (merchant_ref_num ~ '^[A-Za-z0-9]{10}$'),
  user_uid TEXT NOT NULL CHECK (length(btrim(user_uid)) > 0),
  plan_id BIGINT NOT NULL,
  amount_egp NUMERIC(10, 2) NOT NULL CHECK (amount_egp > 0),
  points_amount NUMERIC(10, 2) NOT NULL CHECK (points_amount > 0),
  currency TEXT NOT NULL CHECK (currency = 'EGP'),
  payment_status TEXT NOT NULL CHECK (payment_status = 'COMPLETED'),
  processed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.fawry_verified_orders ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.fawry_verified_orders FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.fawry_verified_orders TO service_role;

CREATE OR REPLACE FUNCTION public.fn_complete_fawry_purchase(p_order_ref UUID)
RETURNS JSON AS $$
DECLARE
  v_order RECORD;
  v_payment RECORD;
  v_wallet RECORD;
  v_amount_label TEXT;
BEGIN
  IF COALESCE(auth.role(), '') <> 'service_role' THEN
    RAISE EXCEPTION 'غير مصرح بصرف الجميلات من هذا المسار';
  END IF;

  SELECT * INTO v_order
  FROM public.fawry_pending_orders
  WHERE order_ref = p_order_ref
  FOR UPDATE;

  IF NOT FOUND OR v_order.payment_status <> 'COMPLETED' THEN
    RAISE EXCEPTION 'طلب فوري غير مكتمل أو غير موجود';
  END IF;

  SELECT * INTO v_payment
  FROM public.fawry_verified_orders
  WHERE order_ref = p_order_ref
  FOR UPDATE;

  IF NOT FOUND OR v_payment.payment_status <> 'COMPLETED' THEN
    RAISE EXCEPTION 'لا يوجد دفع فوري مكتمل لهذا الطلب';
  END IF;

  IF v_payment.processed_at IS NOT NULL THEN
    SELECT * INTO v_wallet
    FROM public.user_wallets
    WHERE uid = v_order.user_uid;

    RETURN json_build_object(
      'success', TRUE,
      'already_processed', TRUE,
      'new_balance', COALESCE(v_wallet.available_points, 0),
      'order_ref', p_order_ref
    );
  END IF;

  IF v_payment.user_uid <> v_order.user_uid
     OR v_payment.plan_id <> v_order.plan_id
     OR v_payment.merchant_ref_num <> v_order.merchant_ref_num
     OR v_payment.amount_egp IS DISTINCT FROM v_order.amount_egp
     OR v_payment.points_amount IS DISTINCT FROM v_order.points_amount
     OR v_payment.currency <> v_order.currency
     OR v_order.currency <> 'EGP'
     OR v_order.provider_reference_number IS DISTINCT FROM v_payment.transaction_id
     OR v_payment.points_amount <= 0 THEN
    RAISE EXCEPTION 'بيانات الدفع لا تطابق طلب الشراء';
  END IF;

  PERFORM public.fn_get_or_create_wallet(v_order.user_uid);

  UPDATE public.user_wallets
  SET available_points = available_points + v_payment.points_amount,
      updated_at = NOW()
  WHERE uid = v_order.user_uid
  RETURNING * INTO v_wallet;

  v_amount_label := v_payment.amount_egp || ' ج.م';

  INSERT INTO public.point_transactions (user_uid, amount, type, note)
  VALUES (
    v_order.user_uid,
    v_payment.points_amount,
    'PURCHASE_FAWRY',
    'شحن ' || v_payment.points_amount || ' جميلة عبر فوري بمبلغ ' ||
      v_amount_label || ' (الطلب #' || p_order_ref || ')'
  );

  INSERT INTO public.app_notifications (recipient_uid, title, message, type)
  VALUES (
    v_order.user_uid,
    '🎉 تم شحن رصيدك بنجاح!',
    'تمت إضافة ' || v_payment.points_amount || ' جميلة إلى محفظتك. رقم الطلب: ' ||
      p_order_ref || '. رصيدك الحالي: ' || v_wallet.available_points || ' جميلة.',
    'payment_success'
  );

  INSERT INTO public.app_notifications (recipient_uid, title, message, type)
  VALUES (
    'ADMIN',
    '💰 عملية شراء جمايل جديدة عبر فوري',
    'قام المستخدم ' || v_order.user_uid || ' بشراء ' || v_payment.points_amount ||
      ' جميلة مقابل ' || v_amount_label || ' (طلب فوري: ' ||
      p_order_ref || ').',
    'admin_payment'
  );

  UPDATE public.fawry_verified_orders
  SET processed_at = NOW()
  WHERE transaction_id = v_payment.transaction_id;

  RETURN json_build_object(
    'success', TRUE,
    'new_balance', v_wallet.available_points,
    'points_awarded', v_payment.points_amount,
    'order_ref', p_order_ref
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

REVOKE ALL ON FUNCTION public.fn_complete_fawry_purchase(UUID)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fn_complete_fawry_purchase(UUID) TO service_role;

NOTIFY pgrst, 'reload schema';
