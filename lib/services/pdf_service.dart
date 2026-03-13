import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/measurement.dart';
import '../models/medicine.dart';

class PdfService {
  static Future<void> generateHealthReport({
    required List<Measurement> measurements,
    required List<Medicine> medicines,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, child: pw.Text("Softably Nabiz - Saglik Raporu")),
          pw.SizedBox(height: 20),
          
          pw.Text("Olcum Gecmisi", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: ['Tur', 'Deger', 'Tarih'],
            data: measurements.map((m) => [
              m.type,
              m.value,
              "${m.date.day}/${m.date.month}/${m.date.year}"
            ]).toList(),
          ),
          
          pw.SizedBox(height: 30),
          pw.Text("Ilac Plani", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: ['Ilac Adi', 'Doz', 'Talimat', 'Durum'],
            data: medicines.map((m) => [
              m.name,
              m.dosage,
              m.instruction,
              m.isTaken ? "Icildi" : "Icilmedi"
            ]).toList(),
          ),
        ],
      ),
    );

    // PDF'i önizle ve paylaş/yazdır penceresini aç
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}