import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class UserController extends ChangeNotifier {
  ProgrammerConstractor programmer = ProgrammerConstractor();

  late TextEditingController? childIdController;

  UserController() {
    childIdController = TextEditingController();
  }

  String displayNameAr() {
    final level = programmer.levelExp;
    if (level == UserRole.junior.name) {
      return "مبرمج مبتدئ";
    } else if (level == UserRole.senior.name) {
      return "مبرمج خبير";
    } else if (level == UserRole.flutter_ui_ux.name) {
      return "مطور واجهات Flutter";
    } else if (level == UserRole.flutter_backend.name) {
      return "مطور خدمات خلفية";
    } else if (level == UserRole.full_stack.name) {
      return "مطور شامل";
    } else if (level == UserRole.qa_tester.name) {
      return "مختبر جودة البرمجيات";
    }
    return "عضو فريق Dozza X";
  }

  Future addUser(BuildContext context) async {
    try {
      await programmer.insert();
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت إضافة المستخدم: ${programmer.name}'), backgroundColor: Colors.green));
      // Clear form
      programmer = ProgrammerConstractor();
      notifyListeners();
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل إضافة المستخدم: $e'), backgroundColor: Colors.red));
    }
  }

  Future updatUser() async {
    await programmer.update();
    notifyListeners();
  }

  Future<ProgrammerConstractor> getData(String? userId) async {
    return await programmer.getProfileData(userId).then((data) => data ?? ProgrammerConstractor());
  }

  void clearCurrentUser() {
    programmer = ProgrammerConstractor();
    childIdController?.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    childIdController?.dispose();
    super.dispose();
  }
}
