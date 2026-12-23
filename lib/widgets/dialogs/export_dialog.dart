import 'dart:convert';

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/wallet_provider.dart';
import '../../services/excel_service.dart';
import '../../services/simpan_berkas.dart';

/// Dialog for exporting data to Excel
class ExportDialog {
  static void show(BuildContext context, {required WalletProvider provider}) {
    int selectedYear = DateTime.now().year;
    int selectedMonth = DateTime.now().month;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Ekspor Data',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Pilih bulan dan tahun yang mau diekspor:',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Month dropdown
                      DropdownButton<int>(
                        value: selectedMonth,
                        dropdownColor: Theme.of(context).cardColor,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                        items: List.generate(12, (index) {
                          const months = [
                            'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                            'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
                          ];
                          return DropdownMenuItem(
                            value: index + 1,
                            child: Text(months[index]),
                          );
                        }),
                        onChanged: (val) =>
                            setDialogState(() => selectedMonth = val!),
                      ),
                      // Year dropdown
                      DropdownButton<int>(
                        value: selectedYear,
                        dropdownColor: Theme.of(context).cardColor,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                        items: List.generate(5, (index) {
                          final int year = DateTime.now().year - 2 + index;
                          return DropdownMenuItem(
                            value: year,
                            child: Text(year.toString()),
                          );
                        }),
                        onChanged: (val) =>
                            setDialogState(() => selectedYear = val!),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                OutlinedButton(
                  child: const Text('Ekspor CSV'),
                  onPressed: () {
                    final messenger = ScaffoldMessenger.of(context);
                    final month = DateTime(selectedYear, selectedMonth);
                    Navigator.pop(ctx);
                    simpanBerkas(
                      messenger,
                      nama: '${ExcelService.fileName(month)}.csv',
                      mime: 'text/csv',
                      // BOM supaya Excel membaca huruf non-Latin dengan benar.
                      isi: () => utf8.encode('\uFEFF${provider.generateCSV(specificMonth: month)}'),
                    );
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.table_chart, size: 18),
                  label: const Text('Ekspor Excel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final messenger = ScaffoldMessenger.of(context);
                    final month = DateTime(selectedYear, selectedMonth);
                    Navigator.pop(ctx);
                    simpanBerkas(
                      messenger,
                      nama: '${ExcelService.fileName(month)}.xlsx',
                      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                      isi: () => ExcelService.buildExcel(provider: provider, month: month)!,
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
