import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/rent_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_card.dart';
import 'package:intl/intl.dart';
import '../utils/file_download.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  Future<void> _generatePdfReport(BuildContext context, RentProvider provider) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('RentPulse Report', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF2C3E50))),
                  pw.Text(DateFormat('dd MMM yyyy').format(DateTime.now()), style: pw.TextStyle(fontSize: 14, color: const PdfColor.fromInt(0xFF7F8C8D))),
                ]
              ),
              pw.Divider(color: const PdfColor.fromInt(0xFFBDC3C7)),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFFF8F9FA),
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: const PdfColor.fromInt(0xFFE0E0E0)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildPdfSummaryItem('Expected Rent', provider.totalExpectedRent, const PdfColor.fromInt(0xFF2980B9)),
                    _buildPdfSummaryItem('Collected Rent', provider.collectedRent, const PdfColor.fromInt(0xFF27AE60)),
                    _buildPdfSummaryItem('Due Rent', provider.dueRent, const PdfColor.fromInt(0xFFE74C3C)),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Text('Hosteller Details', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF2C3E50))),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                context: context,
                headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF34495E)),
                headerStyle: pw.TextStyle(color: const PdfColor.fromInt(0xFFFFFFFF), fontWeight: pw.FontWeight.bold),
                rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFBDC3C7), width: .5))),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                data: <List<String>>[
                  const <String>['Name', 'Room', 'Rent', 'Status', 'Due Date'],
                  ...provider.hostellers.map((h) => [
                        h.name,
                        h.roomNumber,
                        'Rs. ${h.monthlyRent.toStringAsFixed(0)}',
                        h.status.name.toUpperCase(),
                        DateFormat('MMM dd, yyyy').format(h.nextDueDate),
                      ]),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'RentPulse_Report.pdf');
  }

  pw.Widget _buildPdfSummaryItem(String title, double amount, PdfColor color) {
    return pw.Column(
      children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 12, color: const PdfColor.fromInt(0xFF7F8C8D))),
        pw.SizedBox(height: 4),
        pw.Text('Rs. ${amount.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: color)),
      ],
    );
  }

  Future<void> _generateExcelReport(BuildContext context, RentProvider provider) async {
    var excel = Excel.createExcel();
    var sheet = excel['Sheet1'];

    sheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Room'),
      TextCellValue('Rent'),
      TextCellValue('Status'),
      TextCellValue('Due Date'),
    ]);

    for (var h in provider.hostellers) {
      sheet.appendRow([
        TextCellValue(h.name),
        TextCellValue(h.roomNumber),
        DoubleCellValue(h.monthlyRent),
        TextCellValue(h.status.name.toUpperCase()),
        TextCellValue(DateFormat('MMM dd, yyyy').format(h.nextDueDate)),
      ]);
    }

    var fileBytes = excel.save();
    if (fileBytes != null) {
      try {
        if (!kIsWeb) {
          final directory = await getApplicationDocumentsDirectory();
          final file = File('${directory.path}/RentPulse_Report.xlsx');
          await file.writeAsBytes(fileBytes);
          await Share.shareXFiles([XFile(file.path)], text: 'RentPulse Excel Report');
        } else {
          final message = await downloadFile(fileBytes, 'RentPulse_Report.xlsx');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error sharing Excel report: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Reports', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            CustomCard(
              onTap: () => _generatePdfReport(context, provider),
              child: Row(
                children: [
                  Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 40),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Generate PDF Report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        SizedBox(height: 4),
                        Text('Export a formatted PDF of all rent statuses.', style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
                ],
              ),
            ),
            SizedBox(height: 16),
            CustomCard(
              onTap: () => _generateExcelReport(context, provider),
              child: Row(
                children: [
                  Icon(Icons.table_chart, color: Colors.green, size: 40),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Generate Excel Report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        SizedBox(height: 4),
                        Text('Export data to Excel for external processing.', style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
