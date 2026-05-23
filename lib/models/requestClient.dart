import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dozzax/constructor/servicesConstractor.dart';
import 'package:dozzax/constructor/requestConstructor.dart';

class RequestClient extends ChangeNotifier {
  List<ServicesConstractors> availableFeatures = [];
  bool isLoading = true;
  bool isSending = false;
  double baseComplexity = 1.0;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  RequestClient({String name = '', String phone = '', String projectType = '', String details = '', List<ServicesConstractors> features = const []}) {
    nameController.text = name;
    phoneController.text = phone;
    detailsController.text = details;
    availableFeatures = features;
  }

  // جلب البيانات من السيرفر
  Future<void> fetchFeatures() async {
    try {
      isLoading = true;
      notifyListeners();

      final data = await ServicesConstractors(featureName: '', price: 0).getAllData().then((data) => data.map((e) => ServicesConstractors.fromJson(e)).toList());

      availableFeatures = data;
    } catch (e) {
      debugPrint('❌ Error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // تحديث اختيار الميزات
  void toggleFeature(int index, bool selected) {
    availableFeatures[index].selected = selected;
    notifyListeners();
  }

  void updateComplexity(double val) {
    baseComplexity = val;
    notifyListeners();
  }

  // الحسابات التقديرية
  int get totalEstimate {
    int total = availableFeatures.where((f) => f.selected).fold(0, (sum, f) => sum + f.price);
    return (total * baseComplexity).toInt();
  }

  String get totalWeeks {
    //احسب عدد الايام الكلي بناءً على الميزات المختارة
    int totalDays = availableFeatures.where((f) => f.selected).fold(0, (sum, f) => sum + (f.days));
    int day = (totalDays * baseComplexity).ceil();
    // اذا كان اقل من اسبوع ارجع ايام بدلاً من اسابيع
    if (day < 7) return "$day Days";
    // تحويل الأيام إلى أسابيع (تقريبًا)

    int weeks = (day / 7).ceil();
    return "$weeks Weeks";
  }

  // ... داخل الكلاس الخاص بك

  Future<bool> sendRequest() async {
    if (nameController.text.isEmpty || phoneController.text.isEmpty) return false;

    isSending = true;
    notifyListeners();

    try {
      // 1. تجهيز البيانات والميزات المختارة
      final selectedFeatures = availableFeatures.where((f) => f.selected).toList();

      User? user = Supabase.instance.client.auth.currentUser; // جلب uid الحالي أو تعيين 'anonymous' إذا لم يكن مسجلاً
      if (user == null) {
        await Supabase.instance.client.auth.signInAnonymously();
      }
      final newRequest = RequestConstructor(teamMembers: [], name: nameController.text, phone: phoneController.text, projectType: "Custom Development", details: detailsController.text, features: selectedFeatures, uid: user!.id);

      // 2. إرسال الطلب إلى Supabase
      await Supabase.instance.client.from('requistclint').insert(newRequest.baseToJson());

      // 3. الحفظ في SharedPreferences (يتم فقط في حال نجاح الإرسال أعلاه)
      await _saveUserToLocal();

      clearForm();
      return true;
    } catch (e) {
      debugPrint('❌ sendRequest error: $e');
      return false;
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  // دالة منفصلة للحفظ لضمان نظافة الكود (Clean Code)
  Future<void> _saveUserToLocal() async {
    try {
      User? user = Supabase.instance.client.auth.currentUser; // جلب uid الحالي أو تعيين 'anonymous' إذا لم يكن مسجلاً

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', user?.id ?? '');
      debugPrint('✅ تم حفظ بيانات المستخدم محلياً بنجاح');
    } catch (e) {
      debugPrint('⚠️ فشل حفظ البيانات محلياً: $e');
    }
  }

  void clearForm() {
    nameController.clear();
    phoneController.clear();
    detailsController.clear();
    for (var f in availableFeatures) f.selected = false;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    detailsController.dispose();
    super.dispose();
  }
}
