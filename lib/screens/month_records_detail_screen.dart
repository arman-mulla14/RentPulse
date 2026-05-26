import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../providers/rent_provider.dart';
import '../models/rent_record.dart';
import '../models/hosteller.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_card.dart';
import '../utils/file_download.dart';

class MonthRecordsDetailScreen extends StatelessWidget {
  final String monthYear;

  const MonthRecordsDetailScreen({Key? key, required this.monthYear}) : super(key: key);

  Future<void> _generatePdfReport(BuildContext context, List<RentRecord> records) async {
    final pdf = pw.Document();
    
    double totalCollected = 0;
    double totalDue = 0;
    for (var r in records) {
      if (r.status == PaymentStatus.paid) totalCollected += r.amount;
      if (r.status == PaymentStatus.due) totalDue += r.amount;
    }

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
                  pw.Text('RentPulse $monthYear Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF2C3E50))),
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
                    _buildPdfSummaryItem('Collected', totalCollected, const PdfColor.fromInt(0xFF27AE60)),
                    _buildPdfSummaryItem('Due', totalDue, const PdfColor.fromInt(0xFFE74C3C)),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Text('Payment Records', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: const PdfColor.fromInt(0xFF2C3E50))),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                context: context,
                headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF34495E)),
                headerStyle: pw.TextStyle(color: const PdfColor.fromInt(0xFFFFFFFF), fontWeight: pw.FontWeight.bold),
                rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFBDC3C7), width: .5))),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                data: <List<String>>[
                  const <String>['Name', 'Room', 'Amount', 'Status', 'Record Date'],
                  ...records.map((r) => [
                        r.hostellerName,
                        r.roomNumber ?? 'N/A',
                        'Rs. ${r.amount.toStringAsFixed(0)}',
                        r.status.name.toUpperCase(),
                        DateFormat('MMM dd, yyyy').format(r.recordDate),
                      ]),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'RentPulse_${monthYear.replaceAll(' ', '_')}.pdf');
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

  Future<void> _generateExcelReport(BuildContext context, List<RentRecord> records) async {
    var excel = Excel.createExcel();
    var sheet = excel['Sheet1'];

    sheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Room'),
      TextCellValue('Amount'),
      TextCellValue('Status'),
      TextCellValue('Record Date'),
    ]);

    for (var r in records) {
      sheet.appendRow([
        TextCellValue(r.hostellerName),
        TextCellValue(r.roomNumber ?? 'N/A'),
        DoubleCellValue(r.amount),
        TextCellValue(r.status.name.toUpperCase()),
        TextCellValue(DateFormat('MMM dd, yyyy').format(r.recordDate)),
      ]);
    }

    var fileBytes = excel.save();
    if (fileBytes != null) {
      try {
        if (!kIsWeb) {
          final directory = await getApplicationDocumentsDirectory();
          final file = File('${directory.path}/RentPulse_${monthYear.replaceAll(' ', '_')}.xlsx');
          await file.writeAsBytes(fileBytes);
          await Share.shareXFiles([XFile(file.path)], text: 'RentPulse $monthYear Excel Report');
        } else {
          final message = await downloadFile(fileBytes, 'RentPulse_${monthYear.replaceAll(' ', '_')}.xlsx');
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
    final currencyFormatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final filteredRecords = provider.records.where((r) => r.monthYear == monthYear).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('$monthYear Records', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf, color: Colors.redAccent),
            tooltip: 'Generate PDF',
            onPressed: () => _generatePdfReport(context, filteredRecords),
          ),
          IconButton(
            icon: Icon(Icons.table_chart, color: Colors.green),
            tooltip: 'Generate Excel',
            onPressed: () => _generateExcelReport(context, filteredRecords),
          ),
        ],
      ),
      body: filteredRecords.isEmpty
          ? Center(child: Text('No records found.', style: TextStyle(color: AppColors.textSecondary)))
          : ListView.builder(
              padding: EdgeInsets.all(16.0),
              itemCount: filteredRecords.length,
              itemBuilder: (context, index) {
                final record = filteredRecords[index];
                Color statusColor;
                String statusText;
                switch (record.status) {
                  case PaymentStatus.paid:
                    statusColor = AppColors.statusPaid;
                    statusText = 'Paid';
                    break;
                  case PaymentStatus.due:
                    statusColor = AppColors.statusDue;
                    statusText = 'Unpaid';
                    break;
                  case PaymentStatus.pending:
                    statusColor = AppColors.statusPending;
                    statusText = 'Pending';
                    break;
                }

                return Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: CustomCard(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(record.hostellerName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              SizedBox(height: 4),
                              Text('Room ${record.roomNumber ?? "N/A"}', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                              SizedBox(height: 2),
                              Text('Recorded: ${DateFormat('MMM dd, yyyy').format(record.recordDate)}', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(currencyFormatter.format(record.amount), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(height: 4),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: statusColor.withOpacity(0.5)),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
