import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ReportRow {
  const ReportRow(this.cells);
  final List<String> cells;
}

class ReportData {
  const ReportData({
    required this.title,
    required this.subtitle,
    required this.headers,
    required this.rows,
    required this.summaryPairs,
  });

  final String title;
  final String subtitle;
  final List<String> headers;
  final List<ReportRow> rows;
  final List<MapEntry<String, String>> summaryPairs;
}

/// Local PDF, PNG Image, and Text report generator for mobile (Android/iOS).
class ReportExporter {
  ReportExporter._();

  static Future<File> generatePdf(ReportData data) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'LendLedger — ${data.title}',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  '${data.subtitle} • Generated from local demo data',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Wrap(
            spacing: 16,
            runSpacing: 8,
            children: data.summaryPairs
                .map(
                  (e) => pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          e.key,
                          style: const pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.Text(
                          e.value,
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          pw.SizedBox(height: 16),
          if (data.rows.isNotEmpty)
            pw.TableHelper.fromTextArray(
              headers: data.headers,
              data: data.rows.map((r) => r.cells).toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9.5),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
            ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final safeName = data.title.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '_',
    );
    final file = File('${dir.path}/lendledger_$safeName.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  static String formatAsText(ReportData data) {
    final buf = StringBuffer()
      ..writeln('LendLedger — ${data.title}')
      ..writeln(data.subtitle)
      ..writeln('');

    if (data.summaryPairs.isNotEmpty) {
      for (final s in data.summaryPairs) {
        buf.writeln('${s.key}: ${s.value}');
      }
      buf.writeln('');
    }

    if (data.rows.isNotEmpty) {
      buf.writeln(data.headers.join(' | '));
      buf.writeln('----------------------------------------');
      for (final r in data.rows) {
        buf.writeln(r.cells.join(' | '));
      }
    }
    return buf.toString().trimRight();
  }

  static Future<File> generateImage(ReportData data) async {
    const double width = 1080;
    const double pad = 48;
    const double contentWidth = width - pad * 2;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    TextPainter layoutText(
      String text, {
      double fontSize = 24,
      FontWeight weight = FontWeight.w500,
      Color color = const Color(0xFF0F172A),
      double? maxWidth,
    }) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: weight,
            color: color,
            height: 1.3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth ?? contentWidth);
      return tp;
    }

    final titleTp = layoutText(
      'LendLedger — ${data.title}',
      fontSize: 34,
      weight: FontWeight.w800,
      color: const Color(0xFF0F766E),
    );
    final subTp = layoutText(
      data.subtitle,
      fontSize: 22,
      color: const Color(0xFF64748B),
    );

    final summaryPainters = <(TextPainter, TextPainter)>[];
    for (final s in data.summaryPairs) {
      summaryPainters.add((
        layoutText(s.key, fontSize: 19, color: const Color(0xFF64748B)),
        layoutText(s.value, fontSize: 26, weight: FontWeight.w700),
      ));
    }

    final rowPainters = <TextPainter>[];
    if (data.rows.isNotEmpty) {
      rowPainters.add(
        layoutText(
          data.headers.join('   •   '),
          fontSize: 20,
          weight: FontWeight.w700,
          color: const Color(0xFF0F766E),
        ),
      );
      for (final r in data.rows) {
        rowPainters.add(
          layoutText(
            r.cells.join('   •   '),
            fontSize: 20,
            color: const Color(0xFF1E293B),
          ),
        );
      }
    }

    double totalHeight = pad + titleTp.height + 8 + subTp.height + 28;
    if (summaryPainters.isNotEmpty) {
      totalHeight += summaryPainters.length * 64 + 24;
    }
    for (final rp in rowPainters) {
      totalHeight += rp.height + 18;
    }
    totalHeight += pad;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, totalHeight),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, 12),
      Paint()..color = const Color(0xFF0F766E),
    );

    double y = pad;
    titleTp.paint(canvas, Offset(pad, y));
    y += titleTp.height + 8;
    subTp.paint(canvas, Offset(pad, y));
    y += subTp.height + 24;

    if (summaryPainters.isNotEmpty) {
      final boxPaint = Paint()..color = const Color(0xFFF1F5F9);
      for (final (kTp, vTp) in summaryPainters) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(pad, y, contentWidth, 54),
          const Radius.circular(10),
        );
        canvas.drawRRect(rect, boxPaint);
        kTp.paint(canvas, Offset(pad + 18, y + 15));
        vTp.paint(
          canvas,
          Offset(width - pad - 18 - vTp.width, y + 11),
        );
        y += 64;
      }
      y += 16;
    }

    final dividerPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.5;

    for (var i = 0; i < rowPainters.length; i++) {
      final rp = rowPainters[i];
      rp.paint(canvas, Offset(pad, y));
      y += rp.height + 9;
      canvas.drawLine(Offset(pad, y), Offset(width - pad, y), dividerPaint);
      y += 9;
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), totalHeight.ceil());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    final dir = await getTemporaryDirectory();
    final safeName = data.title.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '_',
    );
    final file = File('${dir.path}/lendledger_$safeName.png');
    if (byteData != null) {
      await file.writeAsBytes(byteData.buffer.asUint8List());
    }
    return file;
  }

  static Future<void> shareText(ReportData data) async {
    await Share.share(
      formatAsText(data),
      subject: 'LendLedger — ${data.title}',
    );
  }

  static Future<void> shareFile(File file, String title) async {
    await Share.shareXFiles([XFile(file.path)], text: 'LendLedger: $title');
  }
}
