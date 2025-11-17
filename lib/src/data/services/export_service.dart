import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/models.dart';

enum ExportFormat { csv, pdf }

class ExportService {
  ExportService();

  /// Export expenses to CSV file
  Future<String> exportToCSV(
    List<Expense> expenses,
    List<Category> categories,
  ) async {
    final categoryMap = {for (var cat in categories) cat.id: cat.name};

    final csvData = <List<String>>[
      [
        'Date',
        'Type',
        'Category',
        'Amount (Original)',
        'Currency',
        'Amount (USD)',
        'Notes',
      ],
    ];

    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final numberFormat = NumberFormat.currency(symbol: '', decimalDigits: 2);

    for (final expense in expenses) {
      final categoryName =
          categoryMap[expense.categoryId] ?? expense.categoryId;
      final type = expense.kind == ExpenseKind.income ? 'Income' : 'Expense';
      final amountOriginal = numberFormat.format(expense.amount);
      final amountUsd = numberFormat.format(expense.usdAmount);
      final notes = expense.notes ?? '';

      csvData.add([
        dateFormat.format(expense.date),
        type,
        categoryName,
        amountOriginal,
        expense.currencyCode,
        amountUsd,
        notes,
      ]);
    }

    final csvString = const ListToCsvConverter().convert(csvData);

    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'expenses_$timestamp.csv';
    final filePath = path.join(directory.path, fileName);

    final file = File(filePath);
    await file.writeAsString(csvString);
    return filePath;
  }

  /// Export expenses to PDF file
  Future<String> exportToPDF(
    List<Expense> expenses,
    List<Category> categories,
    Map<String, dynamic> stats,
  ) async {
    final categoryMap = {for (var cat in categories) cat.id: cat.name};

    final pdf = pw.Document();
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    final exportDateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final numberFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 20),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: PdfColors.grey, width: 1),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Expense Tracker Report',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  exportDateFormat.format(DateTime.now()),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(top: 20),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                top: pw.BorderSide(color: PdfColors.grey, width: 1),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          );
        },
        build: (pw.Context context) {
          return [
            pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 30),
              padding: const pw.EdgeInsets.all(15),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Summary',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Total Income:',
                            style: const pw.TextStyle(fontSize: 12),
                          ),
                          pw.Text(
                            numberFormat.format(stats['totalIncome'] ?? 0),
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.green,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Total Expenses:',
                            style: const pw.TextStyle(fontSize: 12),
                          ),
                          pw.Text(
                            numberFormat.format(stats['totalExpenses'] ?? 0),
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.red,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Net Balance:',
                            style: const pw.TextStyle(fontSize: 12),
                          ),
                          pw.Text(
                            numberFormat.format(stats['totalBalance'] ?? 0),
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Transactions:',
                            style: const pw.TextStyle(fontSize: 12),
                          ),
                          pw.Text(
                            '${stats['expenseCount'] ?? 0}',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(1.5),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(1.5),
                4: const pw.FlexColumnWidth(1),
                5: const pw.FlexColumnWidth(1.5),
                6: const pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _buildTableCell('Date', isHeader: true),
                    _buildTableCell('Type', isHeader: true),
                    _buildTableCell('Category', isHeader: true),
                    _buildTableCell('Amount', isHeader: true),
                    _buildTableCell('Currency', isHeader: true),
                    _buildTableCell('USD', isHeader: true),
                    _buildTableCell('Notes', isHeader: true),
                  ],
                ),
                ...expenses.map((expense) {
                  final categoryName =
                      categoryMap[expense.categoryId] ?? expense.categoryId;
                  final type = expense.kind == ExpenseKind.income
                      ? 'Income'
                      : 'Expense';
                  final amountOriginal = numberFormat.format(expense.amount);
                  final amountUsd = numberFormat.format(expense.usdAmount);
                  final notes = expense.notes ?? '';

                  return pw.TableRow(
                    children: [
                      _buildTableCell(dateFormat.format(expense.date)),
                      _buildTableCell(type),
                      _buildTableCell(categoryName),
                      _buildTableCell(amountOriginal),
                      _buildTableCell(expense.currencyCode),
                      _buildTableCell(amountUsd),
                      _buildTableCell(notes),
                    ],
                  );
                }).toList(),
              ],
            ),
          ];
        },
      ),
    );

    final pdfBytes = await pdf.save();
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'expenses_$timestamp.pdf';
    final filePath = path.join(directory.path, fileName);

    final file = File(filePath);
    await file.writeAsBytes(pdfBytes);
    return filePath;
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
