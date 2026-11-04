ALTER TABLE public.paymob_pending_orders
  ADD COLUMN IF NOT EXISTS amount_egp NUMERIC(10, 2);

ALTER TABLE public.paymob_pending_orders
  ALTER COLUMN amount_usd DROP NOT NULL;

ALTER TABLE public.paymob_pending_orders
  DROP CONSTRAINT IF EXISTS paymob_pending_orders_currency_check,
  DROP CONSTRAINT IF EXISTS paymob_pending_orders_currency_amount_check,
  DROP CONSTRAINT IF EXISTS paymob_pending_orders_amount_usd_check;

ALTER TABLE public.paymob_pending_orders
  ADD CONSTRAINT paymob_pending_orders_currency_amount_check
  CHECK (
    currency IN ('USD', 'EGP')
    AND (currency <> 'USD' OR amount_usd IS NOT NULL)
    AND (currency <> 'EGP' OR amount_egp IS NOT NULL)
    AND (amount_usd IS NULL OR amount_usd > 0)
    AND (amount_egp IS NULL OR amount_egp > 0)
  );

ALTER TABLE public.paymob_verified_orders
  ADD COLUMN IF NOT EXISTS amount_egp NUMERIC(10, 2);

ALTER TABLE public.paymob_verified_orders
  ALTER COLUMN amount_usd DROP NOT NULL;

ALTER TABLE public.paymob_verified_orders
  DROP CONSTRAINT IF EXISTS paymob_verified_orders_currency_check,
  DROP CONSTRAINT IF EXISTS paymob_verified_orders_currency_amount_check,
  DROP CONSTRAINT IF EXISTS paymob_verified_orders_amount_usd_check;

ALTER TABLE public.paymob_verified_orders
  ADD CONSTRAINT paymob_verified_orders_currency_amount_check
  CHECK (
    currency IN ('USD', 'EGP')
    AND (currency <> 'USD' OR amount_usd IS NOT NULL)
    AND (currency <> 'EGP' OR amount_egp IS NOT NULL)
    AND (amount_usd IS NULL OR amount_usd > 0)
    AND (amount_egp IS NULL OR amount_egp > 0)
  );

CREATE OR REPLACE FUNCTION public.fn_complete_paymob_purchase(p_order_ref UUID)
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
  FROM public.paymob_pending_orders
  WHERE order_ref = p_order_ref
  FOR UPDATE;

  IF NOT FOUND OR v_order.payment_status <> 'COMPLETED' THEN
    RAISE EXCEPTION 'طلب Paymob غير مكتمل أو غير موجود';
  END IF;

  SELECT * INTO v_payment
  FROM public.paymob_verified_orders
  WHERE order_ref = p_order_ref
  FOR UPDATE;

  IF NOT FOUND OR v_payment.payment_status <> 'COMPLETED' THEN
    RAISE EXCEPTION 'لا يوجد دفع Paymob مكتمل لهذا الطلب';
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
     OR v_payment.points_amount IS DISTINCT FROM v_order.points_amount
     OR v_payment.currency <> v_order.currency
     OR (
       v_order.currency = 'USD'
       AND v_payment.amount_usd IS DISTINCT FROM v_order.amount_usd
     )
     OR (
       v_order.currency = 'EGP'
       AND (
         v_payment.amount_egp IS DISTINCT FROM v_order.amount_egp
         OR v_order.amount_egp IS NULL
       )
     )
     OR v_order.currency NOT IN ('USD', 'EGP')
     OR v_payment.points_amount <= 0 THEN
    RAISE EXCEPTION 'بيانات الدفع لا تطابق طلب الشراء';
  END IF;

  PERFORM public.fn_get_or_create_wallet(v_order.user_uid);

  UPDATE public.user_wallets
  SET available_points = available_points + v_payment.points_amount,
      updated_at = NOW()
  WHERE uid = v_order.user_uid
  RETURNING * INTO v_wallet;

  v_amount_label := CASE
    WHEN v_payment.currency = 'EGP' THEN v_payment.amount_egp || ' ج.م'
    ELSE '$' || v_payment.amount_usd
  END;

  INSERT INTO public.point_transactions (user_uid, amount, type, note)
  VALUES (
    v_order.user_uid,
    v_payment.points_amount,
    'PURCHASE_PAYMOB',
    'شحن ' || v_payment.points_amount || ' جميلة عبر Paymob بمبلغ ' ||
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
    '💰 عملية شراء جمايل جديدة عبر Paymob',
    'قام المستخدم ' || v_order.user_uid || ' بشراء ' || v_payment.points_amount ||
      ' جميلة مقابل ' || v_amount_label || ' (طلب Paymob: ' ||
      p_order_ref || ').',
    'admin_payment'
  );

  UPDATE public.paymob_verified_orders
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

REVOKE ALL ON FUNCTION public.fn_complete_paymob_purchase(UUID)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fn_complete_paymob_purchase(UUID) TO service_role;

NOTIFY pgrst, 'reload schema';
