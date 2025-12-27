import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';

class ExcelService {
  // Simple currency format without intl
  static String _formatCurrency(double amount) {
    final amountInt = amount.toInt();
    final formatted = amountInt.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }
  
  // Simple date format
  static String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 
                    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
  
  static String _getMonthName(int month) {
    const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
                    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return months[month - 1];
  }

  /// Export transactions to a beautifully formatted Excel file
  static Future<String?> exportToExcel({
    required WalletProvider provider,
    required DateTime month,
  }) async {
    try {
      final excel = Excel.createExcel();
      
      // Create our sheet first
      final sheetName = 'Laporan';
      final sheet = excel[sheetName];
      
      // Then delete the default sheet
      if (excel.sheets.containsKey('Sheet1')) {
        excel.delete('Sheet1');
      }
      
      // Get ALL transactions (debug)
      print('DEBUG: Total transactions in provider: ${provider.transactions.length}');
      
      // Get data for selected month
      final transactions = provider.transactions.where((tx) {
        return tx.date.year == month.year && tx.date.month == month.month;
      }).toList()..sort((a, b) => b.date.compareTo(a.date));
      
      print('DEBUG: Transactions for ${month.month}/${month.year}: ${transactions.length}');
      
      final categories = provider.categories;
      final accounts = provider.accounts;
      
      // ========== STYLES ==========
      final headerStyle = CellStyle(
        bold: true,
        fontColorHex: ExcelColor.white,
        backgroundColorHex: ExcelColor.fromHexString('#2D3436'),
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        fontSize: 12,
      );
      
      final incomeStyle = CellStyle(
        fontColorHex: ExcelColor.fromHexString('#00B894'),
        bold: true,
      );
      
      final expenseStyle = CellStyle(
        fontColorHex: ExcelColor.fromHexString('#FF7675'),
        bold: true,
      );
      
      final totalStyle = CellStyle(
        bold: true,
        fontSize: 12,
        backgroundColorHex: ExcelColor.fromHexString('#F8F9FD'),
      );

      // ========== TITLE SECTION ==========
      int currentRow = 0;
      
      // Title
      sheet.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
                  CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow));
      final titleCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow));
      titleCell.value = TextCellValue('LAPORAN KEUANGAN');
      titleCell.cellStyle = CellStyle(
        bold: true,
        fontSize: 16,
        horizontalAlign: HorizontalAlign.Center,
      );
      currentRow++;
      
      // Subtitle - Month
      sheet.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
                  CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow));
      final subtitleCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow));
      subtitleCell.value = TextCellValue('${_getMonthName(month.month).toUpperCase()} ${month.year}');
      subtitleCell.cellStyle = CellStyle(
        fontSize: 12,
        horizontalAlign: HorizontalAlign.Center,
        fontColorHex: ExcelColor.fromHexString('#636E72'),
      );
      currentRow += 2;

      // ========== SUMMARY SECTION ==========
      final totalIncome = transactions
          .where((tx) => categories.any((c) => c.id == tx.categoryId && c.type == TransactionType.income))
          .fold(0.0, (sum, tx) => sum + tx.amount);
      
      final totalExpense = transactions
          .where((tx) => categories.any((c) => c.id == tx.categoryId && c.type == TransactionType.expense))
          .fold(0.0, (sum, tx) => sum + tx.amount);
      
      final balance = totalIncome - totalExpense;
      
      // Summary row
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow))
        ..value = TextCellValue('Total Pemasukan')
        ..cellStyle = totalStyle;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: currentRow))
        ..value = TextCellValue(_formatCurrency(totalIncome))
        ..cellStyle = incomeStyle;
      
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: currentRow))
        ..value = TextCellValue('Total Pengeluaran')
        ..cellStyle = totalStyle;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow))
        ..value = TextCellValue(_formatCurrency(totalExpense))
        ..cellStyle = expenseStyle;
      
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow))
        ..value = TextCellValue('Saldo')
        ..cellStyle = totalStyle;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow))
        ..value = TextCellValue(_formatCurrency(balance))
        ..cellStyle = CellStyle(
          bold: true,
          fontColorHex: balance >= 0 
              ? ExcelColor.fromHexString('#00B894')
              : ExcelColor.fromHexString('#FF7675'),
        );
      
      currentRow += 2;

      // ========== TABLE HEADER ==========
      final headers = ['Tanggal', 'Kategori', 'Akun', 'Tipe', 'Jumlah', 'Catatan'];
      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: currentRow));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }
      currentRow++;

      // ========== DATA ROWS ==========
      for (var tx in transactions) {
        final cat = categories.firstWhere(
          (c) => c.id == tx.categoryId,
          orElse: () => categories.first,
        );
        final acc = accounts.firstWhere(
          (a) => a.id == tx.accountId,
          orElse: () => accounts.first,
        );
        
        final isIncome = cat.type == TransactionType.income;
        final amountStyle = isIncome ? incomeStyle : expenseStyle;
        
        // Date
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow))
          .value = TextCellValue(_formatDate(tx.date));
        
        // Category
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: currentRow))
          .value = TextCellValue(cat.name);
        
        // Account
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: currentRow))
          .value = TextCellValue(acc.name);
        
        // Type
        final typeCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow));
        typeCell.value = TextCellValue(isIncome ? 'Pemasukan' : 'Pengeluaran');
        typeCell.cellStyle = amountStyle;
        
        // Amount
        final amountCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow));
        amountCell.value = TextCellValue(_formatCurrency(tx.amount));
        amountCell.cellStyle = amountStyle;
        
        // Note
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: currentRow))
          .value = TextCellValue(tx.note ?? '-');
        
        currentRow++;
      }

      // ========== COLUMN WIDTHS ==========
      sheet.setColumnWidth(0, 15);  // Tanggal
      sheet.setColumnWidth(1, 18);  // Kategori
      sheet.setColumnWidth(2, 15);  // Akun
      sheet.setColumnWidth(3, 14);  // Tipe
      sheet.setColumnWidth(4, 18);  // Jumlah
      sheet.setColumnWidth(5, 30);  // Catatan

      // ========== SAVE FILE ==========
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'Laporan_${_getMonthName(month.month)}_${month.year}_$timestamp.xlsx';
      final filePath = '${directory.path}/$fileName';
      
      final fileBytes = excel.save();
      if (fileBytes != null) {
        final file = File(filePath);
        await file.writeAsBytes(fileBytes);
        
        // Open the file
        await OpenFile.open(filePath);
        
        return filePath;
      }
      
      return null;
    } catch (e) {
      print('Excel export error: $e');
      return null;
    }
  }
}
