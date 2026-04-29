import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dozzax/constructor/FeaturePrices.dart';
import 'package:dozzax/constructor/requestConstructor.dart';

class RequestClient extends ChangeNotifier {
  List<FeaturePrices> availableFeatures = [];
  bool isLoading = true;
  bool isSending = false;
  double baseComplexity = 1.0;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  RequestClient({String name = '', String phone = '', String projectType = '', String details = '', List<FeaturePrices> features = const []}) {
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

      final data = await FeaturePrices(featureName: '', price: 0)
          .getAllData()
          .then((data) => data.map((e) => FeaturePrices.fromJson(e)).toList());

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
    int total = availableFeatures
        .where((f) => f.selected)
        .fold(0, (sum, f) => sum + f.price);
    return (total * baseComplexity).toInt();
  }

  String get totalWeeks {
    //احسب عدد الايام الكلي بناءً على الميزات المختارة
    int totalDays = availableFeatures
        .where((f) => f.selected)
        .fold(0, (sum, f) => sum + (f.days));
        int day = (totalDays  * baseComplexity).ceil();
        // اذا كان اقل من اسبوع ارجع ايام بدلاً من اسابيع
        if(day < 7) return "$day Days";
        // تحويل الأيام إلى أسابيع (تقريبًا)

    int weeks = (day / 7).ceil();
    return "$weeks Weeks";
    
    }

  // إرسال الطلب
  Future<bool> sendRequest() async {
    if (nameController.text.isEmpty || phoneController.text.isEmpty) return false;

    isSending = true;
    notifyListeners();

    try {
      final selectedFeatures = availableFeatures.where((f) => f.selected).toList();
      final newRequest = RequestConstructor(
        name: nameController.text,
        phone: phoneController.text,
        projectType: "Custom Development",
        details: detailsController.text,
        features: selectedFeatures,
      );

      await Supabase.instance.client.from('requistclint').insert(newRequest.baseToJson());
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