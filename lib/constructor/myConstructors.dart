import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class MyConstructors {
  // إجبار الأبناء على تعريف اسم الجدول
  String get tableName;

  int? id;
  DateTime? date;
  bool updated = false;

  MyConstructors({this.id, this.date}) {
    // تعيين التاريخ الحالي في حال لم يتم تمريره (لعمليات الـ Insert)
    date ??= DateTime.now();
  }

  // تحسين استلام البيانات من JSON ومعالجة الـ Null
  MyConstructors.fromJson(Map<String, dynamic> json) : id = json['id'], date = json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(), updated = true;

  // دالة تحويل البيانات إلى Map مع استبعاد الـ ID في الإضافة لتمكين السيرفر من توليده
  Map<String, dynamic> baseToJson() {
    final Map<String, dynamic> data = {
      if (updated) 'id': id, // تضمين الـ ID فقط في حال كان محدث (للتحديث وليس للإضافة)
      'date': date?.toIso8601String(),
    };
    // في التحديث فقط نرسل الـ ID، أما في الإضافة نتركه للسيرفر
    if (id != null) data['id'] = id;
    return data;
  }

  // جلب كافة البيانات مع معالجة الأخطاء
  Future<List<Map<String, dynamic>>> getAllData() async {
    try {
      final data = await Supabase.instance.client.from(tableName).select().order('id', ascending: true);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("GetAllData Error ($tableName): $e");
      return [];
    }
  }

  // جلب سجل واحد فقط
  Future<List<Map<String, dynamic>>> getRow(int id) async {
    try {
      final bool isConnected = await InternetConnection().hasInternetAccess;
      if (isConnected) {
        final response = await Supabase.instance.client.from(tableName).select().eq('id', id);
        return List<Map<String, dynamic>>.from(response);
      }
    } catch (e) {
      debugPrint("GetRow Error ($tableName): $e");
    }
    return [];
  }

  // جلب سجل واحد فقط
  Future<List<Map<String, dynamic>>> getColumn(String name, dynamic value) async {
    try {
      final bool isConnected = await InternetConnection().hasInternetAccess;
      if (isConnected) {
        final response = await Supabase.instance.client.from(tableName).select().eq(name, value);
        return List<Map<String, dynamic>>.from(response);
      }
    } catch (e) {
      debugPrint("GetRow Error ($tableName): $e");
    }
    return [];
  }

  Future save() async {
    if (id == null) {
      return await insert();
    } else {
      return await update();
    }
  }

  // الإضافة مع إمكانية استلام الكائن المضاف (للحصول على الـ ID الجديد)
  Future<bool> insert() async {
    try {
      final bool isConnected = await InternetConnection().hasInternetAccess;
      if (isConnected) {
        await Supabase.instance.client.from(tableName).insert(baseToJson());
        return true;
      }
    } catch (e) {
      debugPrint("Insert Error ($tableName): $e");
    }
    return false;
  }

  // التحديث بناءً على الـ ID الحالي
  Future<bool> update() async {
    if (id == null) return false;
    try {
      final bool isConnected = await InternetConnection().hasInternetAccess;
      if (isConnected) {
        await Supabase.instance.client.from(tableName).update(baseToJson()).eq('id', id!);
        return true;
      }
    } catch (e) {
      debugPrint("Update Error ($tableName): $e");
    }
    return false;
  }

  // الحذف
  Future<bool> delete() async {
    if (id == null) return false;
    try {
      final bool isConnected = await InternetConnection().hasInternetAccess;
      if (isConnected) {
        await Supabase.instance.client.from(tableName).delete().eq('id', id!);
        return true;
      }
    } catch (e) {
      debugPrint("Delete Error ($tableName): $e");
    }
    return false;
  }
}
