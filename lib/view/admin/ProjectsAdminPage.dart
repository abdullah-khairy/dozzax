import 'dart:typed_data';

import 'package:dozzax/constructor/myProjects/ProjectLinksConstractor.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/constructor/myProjects/AmoProductConstractor.dart';
import 'package:dozzax/constructor/myProjects/PricingPlanConstractor.dart';
import 'package:dozzax/constructor/myProjects/ProductFeatureConstractor.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProjectsAdminPage extends StatefulWidget {
  const ProjectsAdminPage({Key? key}) : super(key: key);

  @override
  State<ProjectsAdminPage> createState() => _ProjectsAdminPageState();
}

class _ProjectsAdminPageState extends State<ProjectsAdminPage> {
  static const _assetsBucket = 'project-assets';
  static const _maxAssetSize = 200 * 1024 * 1024;
  static const _maxImageSize = 15 * 1024 * 1024;
  static const _imageExtensions = ['png', 'jpg', 'jpeg', 'webp'];
  static const _programExtensions = ['apk', 'aab', 'ipa', 'dmg', 'pkg', 'exe', 'msi', 'appx', 'msix', 'zip'];

  List<AmoProductConstractor> _projects = [];
  bool _isLoading = true;
  bool _isSavingOrder = false;

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  Future<void> _fetchProjects() async {
    setState(() => _isLoading = true);
    try {
      final data = await AmoProductConstractor(title: '', description: '', imageUrl: '').getAllData();
      setState(() {
        _projects = data.map((e) => AmoProductConstractor.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      _showSnackBar("خطأ في التحميل: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  void _openFullEditDialog({AmoProductConstractor? project}) {
    final titleCtrl = TextEditingController(text: project?.title ?? "");
    final descCtrl = TextEditingController(text: project?.description ?? "");
    final urlCtrl = TextEditingController(text: project?.imageUrl ?? "");
    Uint8List? selectedImageBytes;
    bool isUploadingImage = false;
    bool isUploadingProgram = false;
    final uploadedAssetUrls = <String>{};

    // --- إعداد حقول روابط المنصات ---
    // نفترض أن AmoProductConstractor يحتوي على حقل links من نوع ProjectLinksConstractor
    final links = project?.projectLinks; // استدعاء الروابط من كائن المشروع
    final macCtrl = TextEditingController(text: links?.macOS ?? "");
    final winCtrl = TextEditingController(text: links?.windows ?? "");
    final iosCtrl = TextEditingController(text: links?.iOS ?? "");
    final androidCtrl = TextEditingController(text: links?.android ?? "");
    final androidTesterCtrl = TextEditingController(text: links?.tester ?? "");
    final webCtrl = TextEditingController(text: links?.web ?? "");

    // نسخ الكائنات لإدارتها داخل الـ Dialog
    List<ProductFeatureConstractor> tempFeatures = List.from(project?.features ?? []);
    List<PricingPlanConstractor> tempPlans = List.from(project?.pricingPlans ?? []);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> pickAndUploadAsset({required TextEditingController controller, required String folder, required bool isImage}) async {
            try {
              final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: isImage ? _imageExtensions : _programExtensions);
              if (files.isEmpty) return;

              final file = files.single;
              final fileSize = await file.length();
              final maxSize = isImage ? _maxImageSize : _maxAssetSize;
              if (fileSize == null || fileSize <= 0) {
                throw StateError('تعذر قراءة حجم الملف المحدد.');
              }
              if (fileSize > maxSize) {
                throw StateError(isImage ? 'الحد الأقصى لحجم الصورة 15 ميجابايت.' : 'الحد الأقصى لحجم ملف البرنامج 200 ميجابايت.');
              }
              final bytes = await file.readAsBytes();
              if (bytes.isEmpty) {
                throw StateError('تعذر قراءة الملف المحدد.');
              }

              setDialogState(() {
                if (isImage) {
                  isUploadingImage = true;
                } else {
                  isUploadingProgram = true;
                }
              });

              final safeName = file.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
              final objectPath = '$folder/${DateTime.now().microsecondsSinceEpoch}_$safeName';
              await Supabase.instance.client.storage.from(_assetsBucket).uploadBinary(objectPath, bytes, fileOptions: FileOptions(contentType: _assetContentType(file.extension), upsert: false));
              final publicUrl = Supabase.instance.client.storage.from(_assetsBucket).getPublicUrl(objectPath);
              uploadedAssetUrls.add(publicUrl);

              setDialogState(() {
                controller.text = publicUrl;
                if (isImage) selectedImageBytes = bytes;
              });
              _showSnackBar(isImage ? 'تم رفع الصورة بنجاح.' : 'تم رفع ملف البرنامج بنجاح.');
            } catch (error) {
              _showSnackBar('تعذر رفع الملف: $error', isError: true);
            } finally {
              if (context.mounted) {
                setDialogState(() {
                  if (isImage) {
                    isUploadingImage = false;
                  } else {
                    isUploadingProgram = false;
                  }
                });
              }
            }
          }

          return AlertDialog(
            backgroundColor: AppColors.surface(context),
            title: Text(project == null ? "إضافة نظام جديد" : "تعديل النظام", style: GoogleFonts.lexend(color: AppColors.text(context))),
            content: SizedBox(
              width: 1000,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader("1. المعلومات الأساسية"),
                    _buildField("عنوان النظام (مثل: AMO POS)", titleCtrl),
                    _buildField("وصف مختصر", descCtrl, isMultiline: true),
                    _buildField("رابط صورة الغلاف", urlCtrl),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton.icon(
                          onPressed: isUploadingImage ? null : () => pickAndUploadAsset(controller: urlCtrl, folder: 'projects/${project?.id ?? 'new'}/images', isImage: true),
                          icon: isUploadingImage ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.image_outlined),
                          label: Text(isUploadingImage ? 'جارٍ رفع الصورة...' : 'اختيار صورة ورفعها'),
                        ),
                        if (selectedImageBytes != null)
                          Image.memory(selectedImageBytes!, width: 100, height: 70, fit: BoxFit.cover)
                        else if (urlCtrl.text.startsWith('https://'))
                          Image.network(
                            urlCtrl.text,
                            width: 100,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(Icons.broken_image, color: AppColors.secondaryText(context)),
                          ),
                      ],
                    ),

                    Divider(color: Theme.of(context).dividerColor, height: 50),

                    // --- القسم الجديد: روابط المنصات ---
                    _buildSectionHeader("2. روابط المنصات المتاحة (Platform Links)"),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFieldicon(
                            "رابط أو ملف macOS",
                            macCtrl,
                            icon: Icons.apple,
                            onUpload: () => pickAndUploadAsset(controller: macCtrl, folder: 'projects/${project?.id ?? 'new'}/programs/macos', isImage: false),
                            isUploading: isUploadingProgram,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildFieldicon(
                            "رابط أو ملف iOS",
                            iosCtrl,
                            icon: Icons.phone_iphone,
                            onUpload: () => pickAndUploadAsset(controller: iosCtrl, folder: 'projects/${project?.id ?? 'new'}/programs/ios', isImage: false),
                            isUploading: isUploadingProgram,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: _buildFieldicon("رابط Tester", androidTesterCtrl, icon: Icons.android)),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildFieldicon(
                            "رابط أو ملف Android",
                            androidCtrl,
                            icon: Icons.android,
                            onUpload: () => pickAndUploadAsset(controller: androidCtrl, folder: 'projects/${project?.id ?? 'new'}/programs/android', isImage: false),
                            isUploading: isUploadingProgram,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFieldicon(
                            "رابط أو ملف Windows",
                            winCtrl,
                            icon: Icons.window,
                            onUpload: () => pickAndUploadAsset(controller: winCtrl, folder: 'projects/${project?.id ?? 'new'}/programs/windows', isImage: false),
                            isUploading: isUploadingProgram,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(child: _buildFieldicon("رابط Web Dashboard", webCtrl, icon: Icons.language)),
                      ],
                    ),

                    Divider(color: Theme.of(context).dividerColor, height: 50),

                    _buildSectionHeader("3. الميزات التقنية (Product Features)"),
                    ...tempFeatures.asMap().entries.map((entry) {
                      int idx = entry.key;
                      return _buildFeatureEditor(feature: entry.value, onDelete: () => setDialogState(() => tempFeatures.removeAt(idx)));
                    }).toList(),
                    _buildAddButton("إضافة ميزة تقنية", () => setDialogState(() => tempFeatures.add(ProductFeatureConstractor(title: '', description: '', iconName: 'rocket_launch')))),

                    Divider(color: Theme.of(context).dividerColor, height: 50),

                    _buildSectionHeader("4. خطط الأسعار (Pricing Plans)"),
                    ...tempPlans.asMap().entries.map((entry) {
                      int idx = entry.key;
                      return _buildPlanEditor(plan: entry.value, onDelete: () => setDialogState(() => tempPlans.removeAt(idx)), onUpdate: () => setDialogState(() {}));
                    }).toList(),
                    _buildAddButton("إضافة خطة سعرية", () => setDialogState(() => tempPlans.add(PricingPlanConstractor(planName: '', price: '0', subtitle: '')))),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: isUploadingImage || isUploadingProgram ? null : () => Navigator.pop(context), child: const Text("إلغاء")),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.all(20)),

                onPressed: isUploadingImage || isUploadingProgram
                    ? null
                    : () async {
                        // تجميع روابط المنصات في الكائن الخاص بها
                        final updatedLinks = ProjectLinksConstractor(
                          macOS: macCtrl.text.isEmpty ? null : macCtrl.text,
                          windows: winCtrl.text.isEmpty ? null : winCtrl.text,
                          iOS: iosCtrl.text.isEmpty ? null : iosCtrl.text,
                          android: androidCtrl.text.isEmpty ? null : androidCtrl.text,
                          web: webCtrl.text.isEmpty ? null : webCtrl.text,
                          tester: androidTesterCtrl.text.isEmpty ? null : androidTesterCtrl.text,
                        );

                        final result = AmoProductConstractor(
                          id: project?.id,
                          title: titleCtrl.text,
                          description: descCtrl.text,
                          imageUrl: urlCtrl.text,
                          displayOrder: project?.displayOrder ?? _nextProjectOrder,
                          features: tempFeatures,
                          pricingPlans: tempPlans,
                          projectLinks: updatedLinks, // ربط الروابط بالمشروع
                        );

                        try {
                          var saved = false;
                          if (project == null) {
                            saved = await result.insert();
                          } else {
                            result.updated = true;
                            saved = await result.update();
                          }
                          if (!saved) {
                            throw StateError('لم يتم حفظ بيانات النظام. تحقق من الاتصال والصلاحيات.');
                          }
                          final currentAssetUrls = {
                            urlCtrl.text,
                            macCtrl.text,
                            winCtrl.text,
                            iosCtrl.text,
                            androidCtrl.text,
                          };
                          final previousAssetUrls = {
                            project?.imageUrl,
                            links?.macOS,
                            links?.windows,
                            links?.iOS,
                            links?.android,
                          }.whereType<String>();
                          final obsoleteAssetUrls = {
                            ...previousAssetUrls,
                            ...uploadedAssetUrls,
                          }..removeAll(currentAssetUrls);
                          final obsoleteObjectPaths = obsoleteAssetUrls
                              .map(_projectAssetObjectPath)
                              .whereType<String>()
                              .toSet();
                          if (obsoleteObjectPaths.isNotEmpty) {
                            try {
                              await Supabase.instance.client.storage.from(_assetsBucket).remove(obsoleteObjectPaths.toList());
                            } catch (error) {
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              _fetchProjects();
                              _showSnackBar('تم حفظ النظام، لكن تعذر حذف الملف القديم: $error', isError: true);
                              return;
                            }
                          }
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          _fetchProjects();
                          _showSnackBar("تم حفظ جميع التعديلات وحذف الملفات والصور القديمة بنجاح");
                        } catch (error) {
                          _showSnackBar('تعذر حفظ النظام: $error', isError: true);
                        }
                      },
                child: Text("حفظ النظام بالكامل", style: const TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  String? _projectAssetObjectPath(String url) {
    final uri = Uri.tryParse(url);
    final sampleUrl = Uri.parse(
      Supabase.instance.client.storage.from(_assetsBucket).getPublicUrl('__asset_path_check__'),
    );
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.origin != sampleUrl.origin) {
      return null;
    }

    final segments = uri.pathSegments;
    for (var i = 0; i <= segments.length - 5; i++) {
      if (segments[i] == 'storage' &&
          segments[i + 1] == 'v1' &&
          segments[i + 2] == 'object' &&
          segments[i + 3] == 'public' &&
          segments[i + 4] == _assetsBucket) {
        final objectPath = segments.skip(i + 5).join('/');
        return objectPath.isEmpty ? null : objectPath;
      }
    }
    return null;
  }

  String _assetContentType(String? extension) {
    switch (extension?.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'apk':
        return 'application/vnd.android.package-archive';
      case 'zip':
        return 'application/zip';
      case 'dmg':
        return 'application/x-apple-diskimage';
      case 'exe':
        return 'application/vnd.microsoft.portable-executable';
      default:
        return 'application/octet-stream';
    }
  }

  int get _nextProjectOrder => _projects.isEmpty
      ? 0
      : _projects.map((project) => project.displayOrder).reduce((a, b) => a > b ? a : b) + 1;

  Future<void> _reorderProjects(int oldIndex, int newIndex) async {
    if (_isSavingOrder || oldIndex == newIndex) return;

    setState(() {
      final project = _projects.removeAt(oldIndex);
      _projects.insert(newIndex, project);
      for (var index = 0; index < _projects.length; index++) {
        _projects[index].displayOrder = index;
      }
      _isSavingOrder = true;
    });

    try {
      for (var index = 0; index < _projects.length; index++) {
        final project = _projects[index];
        await Supabase.instance.client
            .from('amo_products')
            .update({'display_order': index})
            .eq('id', project.id!);
      }
      if (mounted) _showSnackBar('تم حفظ ترتيب المشاريع.');
    } catch (error) {
      if (!mounted) return;
      _showSnackBar('تعذر حفظ ترتيب المشاريع: $error', isError: true);
      await _fetchProjects();
    } finally {
      if (mounted) setState(() => _isSavingOrder = false);
    }
  }

  // تعديل بسيط على _buildField لدعم الأيقونات
  Widget _buildFieldicon(String label, TextEditingController ctrl, {bool isMultiline = false, IconData? icon, VoidCallback? onUpload, bool isUploading = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextField(
      controller: ctrl,
      maxLines: isMultiline ? 3 : 1,
      style: TextStyle(color: AppColors.text(context)),
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: AppColors.primary, size: 20) : null,
        labelText: label,
        labelStyle: TextStyle(color: AppColors.secondaryText(context)),
        suffixIcon: onUpload == null
            ? null
            : IconButton(
                tooltip: 'رفع ملف البرنامج',
                onPressed: isUploading ? null : onUpload,
                icon: isUploading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.upload_file, color: AppColors.primary),
              ),
        filled: true,
        fillColor: AppColors.surface(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
    ),
  ); // محرر الميزات التقنية

  Widget _buildFeatureEditor({required ProductFeatureConstractor feature, required VoidCallback onDelete}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              initialValue: feature.title,
              onChanged: (v) => feature.title = v,
              decoration: _inputDeco("اسم الميزة"),
              style: TextStyle(color: AppColors.text(context), fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              initialValue: feature.description,
              onChanged: (v) => feature.description = v,
              decoration: _inputDeco("الوصف"),
              style: TextStyle(color: AppColors.text(context), fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  // محرر خطط الأسعار
  // محرر خطط الأسعار المطور ليشمل includedFeatures
  Widget _buildPlanEditor({required PricingPlanConstractor plan, required VoidCallback onDelete, required VoidCallback onUpdate}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(15),
        border: plan.isFeatured ? Border.all(color: AppColors.primary) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: plan.planName,
                  onChanged: (v) => plan.planName = v,
                  decoration: _inputDeco("اسم الخطة"),
                  style: TextStyle(color: AppColors.text(context)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  initialValue: plan.price,
                  onChanged: (v) => plan.price = v,
                  decoration: _inputDeco("السعر"),
                  style: TextStyle(color: AppColors.text(context)),
                ),
              ),
              Checkbox(
                value: plan.isFeatured,
                onChanged: (v) {
                  plan.isFeatured = v!;
                  onUpdate();
                },
                activeColor: AppColors.primary,
              ),
              IconButton(
                icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: plan.subtitle,
            onChanged: (v) => plan.subtitle = v,
            decoration: _inputDeco("الوصف الفرعي"),
            style: TextStyle(color: AppColors.secondaryText(context), fontSize: 12),
          ),

          const SizedBox(height: 15),
          // --- قسم الميزات المضمنة في الخطة (Included Features) ---
          Text(
            "ميزات هذه الخطة:",
            style: GoogleFonts.lexend(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // عرض الميزات الحالية كحقول نصية قابلة للتعديل
          ...plan.includedFeatures.asMap().entries.map((entry) {
            int fIdx = entry.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Icon(Icons.check, size: 14, color: Theme.of(context).brightness == Brightness.dark ? Colors.greenAccent : Colors.green.shade800),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue: entry.value,
                      onChanged: (newVal) => plan.includedFeatures[fIdx] = newVal,
                      style: TextStyle(color: AppColors.text(context), fontSize: 13),
                      decoration: _inputDeco("مثال: دعم فني 24/7"),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.remove_circle_outline, size: 18, color: AppColors.secondaryText(context)),
                    onPressed: () {
                      plan.includedFeatures.removeAt(fIdx);
                      onUpdate(); // تحديث الواجهة لحذف السطر
                    },
                  ),
                ],
              ),
            );
          }).toList(),

          // زر إضافة ميزة نصية جديدة داخل الخطة
          TextButton.icon(
            onPressed: () {
              plan.includedFeatures.add(""); // إضافة حقل نصي فارغ
              onUpdate(); // تحديث الواجهة لإظهار السطر الجديد
            },
            icon: const Icon(Icons.add, size: 16, color: Colors.greenAccent),
            label: Text("إضافة ميزة للخطة", style: TextStyle(fontSize: 11, color: Theme.of(context).brightness == Brightness.dark ? Colors.greenAccent : Colors.green.shade800)),
          ),
        ],
      ),
    );
  }

  // التصميم العام للحقول
  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.secondaryText(context), fontSize: 12),
    filled: true,
    fillColor: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBg : AppColors.lightSecondary,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    isDense: true,
  );

  Widget _buildSectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      title,
      style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
    ),
  );

  Widget _buildField(String label, TextEditingController ctrl, {bool isMultiline = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextField(
      controller: ctrl,
      maxLines: isMultiline ? 3 : 1,
      style: TextStyle(color: AppColors.text(context)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.secondaryText(context)),
        filled: true,
        fillColor: AppColors.surface(context),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _buildAddButton(String text, VoidCallback onTap) => TextButton.icon(
    onPressed: onTap,
    icon: const Icon(Icons.add_circle_outline, size: 20),
    label: Text(text, style: GoogleFonts.lexend()),
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        title: Text("Dozza X - Master Admin", style: GoogleFonts.lexend(color: AppColors.text(context))),
        backgroundColor: AppColors.surface(context),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _isSavingOrder ? null : _fetchProjects)],
      ),
      floatingActionButton: FloatingActionButton.extended(backgroundColor: AppColors.primary, onPressed: _isSavingOrder ? null : () => _openFullEditDialog(), icon: const Icon(Icons.add), label: const Text("إضافة نظام جديد")),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_isSavingOrder) const LinearProgressIndicator(),
                  Expanded(
                    child: ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      padding: const EdgeInsets.all(25),
                      itemCount: _projects.length,
                      onReorderItem: _reorderProjects,
                      itemBuilder: (context, index) {
                        final p = _projects[index];
                        return Card(
                          key: ValueKey(p.id),
                          color: AppColors.surface(context),
                          elevation: 3,
                          shadowColor: AppColors.primary.withOpacity(isDark ? 0.12 : 0.08),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                          margin: const EdgeInsets.only(bottom: 15),
                          child: ListTile(
                            leading: Image.network(p.imageUrl, width: 50, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                            title: Text(
                              p.title,
                              style: TextStyle(color: AppColors.text(context), fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text("${p.features.length} ميزات | ${p.pricingPlans.length} خطط", style: TextStyle(color: AppColors.secondaryText(context))),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ReorderableDragStartListener(
                                  index: index,
                                  child: const Tooltip(
                                    message: 'اسحب لتغيير الترتيب',
                                    child: Icon(Icons.drag_handle, color: Colors.grey),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blueAccent),
                                  onPressed: _isSavingOrder ? null : () => _openFullEditDialog(project: p),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: _isSavingOrder
                                      ? null
                                      : () async {
                                          await p.delete();
                                          _fetchProjects();
                                        },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: isError ? Colors.redAccent : AppColors.primary));
}
