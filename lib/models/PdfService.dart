import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart' as intl;
import 'package:dozzax/constructor/requestConstructor.dart';
import 'package:dozzax/constructor/RoadmapConstructor.dart';
import 'package:dozzax/utils/currency_amounts.dart';

class PdfService {
  static Future<void> generateVisualQuotation(
    RequestConstructor request,
  ) async {
    final pdf = pw.Document();

    // 1. تحميل الخطوط العربية (Tajawal) لضمان الاحترافية
    final ByteData fontData = await rootBundle.load(
      "fonts/Tajawal/Tajawal-Regular.ttf",
    );
    final ByteData fontBoldData = await rootBundle.load(
      "fonts/Tajawal/Tajawal-Bold.ttf",
    );

    final arabicFont = pw.Font.ttf(fontData);
    final boldArabicFont = pw.Font.ttf(fontBoldData);

    // 2. حساب المجموع الكلي
    double totalAmount = request.features.fold(
      0,
      (sum, item) => sum + item.price,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: arabicFont, bold: boldArabicFont),
        build: (context) {
          return [
            // الهيدر
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: _buildHeader(boldArabicFont),
            ),

            pw.SizedBox(height: 10),
            pw.Divider(color: PdfColors.blue900, thickness: 1.5),
            pw.SizedBox(height: 15),

            // معلومات العميل
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: _buildClientInfo(request, boldArabicFont, arabicFont),
            ),

            pw.SizedBox(height: 25),

            //تفاصيل طلب العميل والمشروع
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(
                "تفاصيل طلب العميل والمشروع:",
                style: pw.TextStyle(
                  font: boldArabicFont,
                  fontSize: 16,
                  color: PdfColors.blue900,
                ),
              ),
            ),
            pw.SizedBox(height: 10),

            //تفاصيل طلب العميل والمشروع
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(
                request.details,
                style: pw.TextStyle(
                  font: arabicFont,
                  fontSize: 10,
                  color: PdfColors.grey800,
                ),
              ),
            ),
            pw.SizedBox(height: 25),

            // العنوان الرئيسي لقسم خارطة الطريق
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(
                "تفاصيل خطة التنفيذ لكل ميزة (Roadmap):",
                style: pw.TextStyle(
                  font: boldArabicFont,
                  fontSize: 16,
                  color: PdfColors.blue900,
                ),
              ),
            ),

            pw.SizedBox(height: 20),

            // --- القسم الخارق: عرض الخدمة وتحتها خطواتها ---
            ...request.features.map((service) {
              return pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // تصميم عنوان الخدمة كنود رئيسي
                    _buildServiceHeaderNode(
                      service.featureName,
                      service.price,
                      boldArabicFont,
                    ),

                    if (service.roadmaps.isEmpty)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(
                          right: 40,
                          bottom: 20,
                        ),
                        child: pw.Text(
                          "خطوات التنفيذ ستحدد لاحقاً لهذا القسم.",
                          style: pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey600,
                          ),
                        ),
                      )
                    else
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(
                          right: 20,
                          top: 5,
                          bottom: 20,
                        ),
                        child: pw.Column(
                          children: service.roadmaps.asMap().entries.map((
                            entry,
                          ) {
                            int idx = entry.key;
                            var step = entry.value;
                            return pw.Column(
                              children: [
                                _buildDynamicStepNode(
                                  step,
                                  boldArabicFont,
                                  arabicFont,
                                ),
                                if (idx != service.roadmaps.length - 1)
                                  _buildConnectorLine(),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),

            pw.SizedBox(height: 30),

            // ملخص التكلفة
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: _buildSummaryAndSignature(
                totalAmount,
                boldArabicFont,
                arabicFont,
              ),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'عرض_سعر_DozzaX_${request.name}.pdf',
    );
  }

  // تحديث استدعاء الدالة داخل الماب (Map) في build:
  // _buildServiceHeaderNode(service.featureName, service.price, boldArabicFont),

  static pw.Widget _buildServiceHeaderNode(
    String name,
    int price,
    pw.Font bold,
  ) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 5),
      padding: const pw.EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue900,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment:
            pw.MainAxisAlignment.spaceBetween, // لتوزيع الاسم والسعر
        children: [
          pw.Row(
            children: [
              pw.Icon(
                const pw.IconData(0xe87d),
                color: PdfColors.white,
                size: 14,
              ),
              pw.SizedBox(width: 10),
              pw.Text(
                name,
                style: pw.TextStyle(
                  font: bold,
                  fontSize: 13,
                  color: PdfColors.white,
                ),
              ),
            ],
          ),
          // عرض السعر الخاص بالخدمة
          pw.Text(
            CurrencyAmounts.formatEgp(CurrencyAmounts.usdToEgp(price)),
            style: pw.TextStyle(
              font: bold,
              fontSize: 13,
              color: PdfColors.blue100,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildHeader(pw.Font boldFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Dozza X",
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 28,
                color: PdfColors.blue900,
              ),
            ),
            pw.Text(
              "وكالة تطوير برمجيات فلاتر متكاملة",
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
            // إضافة الموقع الإلكتروني هنا
            pw.UrlLink(
              destination: 'https://dozzax.com',
              child: pw.Text(
                "dozzax.com",
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.blue700,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              "عرض سعر فني وتقني",
              style: pw.TextStyle(font: boldFont, fontSize: 18),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              "تاريخ الإصدار: ${intl.DateFormat('yyyy-MM-dd').format(DateTime.now())}",
              style: const pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildClientInfo(
    RequestConstructor request,
    pw.Font bold,
    pw.Font reg,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: PdfColors.blue100),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "إلى السيد/ة:",
                style: pw.TextStyle(
                  font: bold,
                  fontSize: 10,
                  color: PdfColors.blue900,
                ),
              ),
              pw.Text(
                request.name,
                style: pw.TextStyle(font: bold, fontSize: 14),
              ),
              pw.Text(
                "هاتف: ${request.phone}",
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                "طبيعة المشروع:",
                style: pw.TextStyle(
                  font: bold,
                  fontSize: 10,
                  color: PdfColors.blue900,
                ),
              ),
              pw.SizedBox(height: 5),

              pw.Text(
                request.projectType,
                style: pw.TextStyle(font: bold, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildDynamicStepNode(
    RoadmapConstructor step,
    pw.Font bold,
    pw.Font reg,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.blue900, width: 0.5),
        borderRadius: pw.BorderRadius.circular(10),
        color: PdfColors.white,
      ),
      child: pw.Row(
        children: [
          pw.Container(
            width: 20,
            height: 20,
            decoration: const pw.BoxDecoration(
              color: PdfColors.blue900,
              shape: pw.BoxShape.circle,
            ),
            child: pw.Center(
              child: pw.Text(
                "${step.stepOrder}",
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 9),
              ),
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  step.titleAr,
                  style: pw.TextStyle(
                    font: bold,
                    fontSize: 11,
                    color: PdfColors.blue900,
                  ),
                ),
                pw.Text(
                  step.descriptionAr,
                  style: pw.TextStyle(
                    font: reg,
                    fontSize: 8,
                    color: PdfColors.grey800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildConnectorLine() {
    return pw.Container(
      height: 10,
      margin: const pw.EdgeInsets.only(right: 25),
      child: pw.VerticalDivider(color: PdfColors.blue900, thickness: 1),
    );
  }

  static pw.Widget _buildSummaryAndSignature(
    double total,
    pw.Font bold,
    pw.Font reg,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey200),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "مراحل الدفع المقترحة:",
                style: pw.TextStyle(
                  font: bold,
                  fontSize: 10,
                  color: PdfColors.blue900,
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                "• 60% دفعة أولى لبدء العمل والتحليل.",
                style: pw.TextStyle(font: reg, fontSize: 8),
              ),
              pw.Text(
                "• 30% بعد الانتهاء من مرحلة التصميم وواجهات المستخدم.",
                style: pw.TextStyle(font: reg, fontSize: 8),
              ),
              pw.Text(
                "• 10% عند التسليم النهائي والرفع للمتاجر.",
                style: pw.TextStyle(font: reg, fontSize: 8),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Row(
                children: [
                  pw.Text(
                    "المبلغ الإجمالي المستحق: ",
                    style: pw.TextStyle(font: bold, fontSize: 12),
                  ),
                  pw.Text(
                    CurrencyAmounts.formatEgp(CurrencyAmounts.usdToEgp(total)),
                    style: pw.TextStyle(
                      font: bold,
                      fontSize: 18,
                      color: PdfColors.blue900,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),

              pw.Text(
                "ملاحظة: السعر بالجنيه المصري، ولا يشمل السورس (الكود المصدري). تُحدد الضرائب إن وجدت في عرض السعر النهائي.",
                style: pw.TextStyle(
                  font: reg,
                  fontSize: 8,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 15),
              pw.Text(
                "التوقيع الرقمي المعتمد",
                style: pw.TextStyle(font: bold, fontSize: 10),
              ),
              pw.SizedBox(height: 5),

              pw.Text(
                "Dozza X Software Solutions",
                style: pw.TextStyle(
                  font: reg,
                  fontSize: 9,
                  color: PdfColors.blue900,
                ),
              ),
              pw.Container(
                width: 100,
                height: 1,
                color: PdfColors.blue900,
                margin: const pw.EdgeInsets.only(top: 2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
