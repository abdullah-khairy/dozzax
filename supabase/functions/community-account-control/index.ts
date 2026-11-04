import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const jsonResponse = (body: Record<string, unknown>, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return jsonResponse({ success: false, message: "طريقة الطلب غير مدعومة." }, 405);
  }

  try {
    const authorization = request.headers.get("Authorization");
    if (!authorization?.startsWith("Bearer ")) {
      return jsonResponse({ success: false, message: "يجب تسجيل الدخول أولاً." }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !anonKey || !serviceRoleKey) {
      throw new Error("إعدادات خدمة إدارة الحساب غير مكتملة.");
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authorization } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: authData, error: authError } = await userClient.auth.getUser();
    if (authError || !authData.user) {
      return jsonResponse({ success: false, message: "جلسة الدخول غير صالحة." }, 401);
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: profile, error: profileError } = await adminClient
      .from("programmer")
      .select("admin, block")
      .eq("uid", authData.user.id)
      .maybeSingle();
    if (profileError) throw profileError;
    if (profile?.admin !== true || profile.block === true) {
      return jsonResponse({ success: false, message: "غير مصرح لك بإدارة الحسابات." }, 403);
    }
    const { data: accountControl, error: accountControlError } = await adminClient
      .from("community_account_controls")
      .select("is_suspended")
      .eq("user_uid", authData.user.id)
      .maybeSingle();
    if (accountControlError) throw accountControlError;
    if (accountControl?.is_suspended === true) {
      return jsonResponse({ success: false, message: "الحساب الإداري موقوف." }, 403);
    }

    const body = await request.json() as Record<string, unknown>;
    const customerUid = typeof body.customer_uid === "string"
      ? body.customer_uid.trim()
      : "";
    const isSuspended = body.is_suspended;
    const reason = typeof body.reason === "string" ? body.reason.trim() : "";
    if (!customerUid || typeof isSuspended !== "boolean" || reason.length < 3 ||
        reason.length > 300) {
      return jsonResponse({
        success: false,
        message: "بيانات الحساب أو الحالة أو سبب الإجراء غير صالح.",
      }, 400);
    }

    if (isSuspended) {
      const { data, error } = await userClient.rpc(
        "fn_admin_set_community_account_suspension",
        {
          p_customer_uid: customerUid,
          p_is_suspended: true,
          p_reason: reason,
        },
      );
      if (error) throw error;

      const { error: banError } = await adminClient.auth.admin.updateUserById(
        customerUid,
        { ban_duration: "876000h" },
      );
      if (banError) {
        console.error("Auth suspension failed after database suspension:", banError);
        return jsonResponse({
          success: false,
          account_suspended: true,
          message: "تم إيقاف الحساب داخل التطبيق، لكن تعذر منع تسجيل الدخول. راجع إعدادات Supabase Auth.",
        }, 502);
      }
      return jsonResponse({ ...data, success: true });
    }

    const { error: unbanError } = await adminClient.auth.admin.updateUserById(
      customerUid,
      { ban_duration: "none" },
    );
    if (unbanError) throw unbanError;

    const { data, error } = await userClient.rpc(
      "fn_admin_set_community_account_suspension",
      {
        p_customer_uid: customerUid,
        p_is_suspended: false,
        p_reason: reason,
      },
    );
    if (error) {
      const { error: rebanError } = await adminClient.auth.admin.updateUserById(
        customerUid,
        { ban_duration: "876000h" },
      );
      if (rebanError) {
        throw new Error(
          `تعذر إعادة تفعيل الحساب وتعذر إعادته إلى حالة الإيقاف الآمن: ${error.message}; ${rebanError.message}`,
        );
      }
      throw error;
    }

    return jsonResponse({ ...data, success: true });
  } catch (error) {
    console.error("Community account control error:", error);
    const message = error instanceof Error
      ? error.message
      : "تعذر تحديث حالة الحساب.";
    return jsonResponse({ success: false, message }, 500);
  }
});
