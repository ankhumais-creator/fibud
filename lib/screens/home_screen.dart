import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';
import '../services/excel_service.dart';
import '../widgets/donut_chart.dart';
import '../widgets/transaction_list.dart';
import 'manage_categories_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  final WalletProvider provider;

  const HomeScreen({super.key, required this.provider});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String? _selectedCategoryId;
  late AnimationController _gridAnimController;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderUpdate);
    
    _gridAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _gridAnimController.forward();
  }

  void _onProviderUpdate() {
    setState(() {});
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderUpdate);
    _gridAnimController.dispose();
    super.dispose();
  }

  void _showAddTransactionModal(BuildContext context, TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTransactionModal(
        type: type, 
        provider: widget.provider,
        onSubmit: () => setState((){}),
      ),
    );
  }

  void _showEditTransactionModal(BuildContext context, TransactionItem item) {
    final category = widget.provider.getCategoryById(item.categoryId);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTransactionModal(
        type: category.type,
        provider: widget.provider,
        editItem: item,
        onSubmit: () => setState((){}),
      ),
    );
  }

  void _showSetBudgetDialog(BuildContext context, Category category) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final TextEditingController controller = TextEditingController(
      text: category.budget > 0 ? category.budget.toInt().toString() : ''
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text("Set Anggaran: ${category.name}", style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            labelText: "Batas Anggaran Bulanan (Rp)",
            hintText: "Contoh: 1000000",
            hintStyle: TextStyle(color: Colors.grey[600]),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey)),
            focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("BATAL", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? 0;
              widget.provider.setCategoryBudget(category.id, val);
              Navigator.pop(ctx);
            },
            child: const Text("SIMPAN"),
          )
        ],
      ),
    );
  }

  // --- FITUR BARU: DIALOG EXPORT BULANAN ---
  void _showExportDialog() {
    // Default ke bulan saat ini
    int selectedYear = DateTime.now().year;
    int selectedMonth = DateTime.now().month;
    
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text("Ekspor Data Excel", style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Pilih Bulan dan Tahun data yang ingin diunduh:", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Dropdown Bulan
                      DropdownButton<int>(
                        value: selectedMonth,
                        dropdownColor: Theme.of(context).cardColor,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
                        items: List.generate(12, (index) {
                          const months = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Ags", "Sep", "Okt", "Nov", "Des"];
                          return DropdownMenuItem(value: index + 1, child: Text(months[index]));
                        }),
                        onChanged: (val) => setDialogState(() => selectedMonth = val!),
                      ),
                      // Dropdown Tahun
                      DropdownButton<int>(
                        value: selectedYear,
                        dropdownColor: Theme.of(context).cardColor,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold),
                        items: List.generate(5, (index) {
                          int year = DateTime.now().year - 2 + index; // Range: -2 tahun s/d +2 tahun
                          return DropdownMenuItem(value: year, child: Text(year.toString()));
                        }),
                        onChanged: (val) => setDialogState(() => selectedYear = val!),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("BATAL", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.table_chart, size: 18),
                  label: const Text("EXPORT EXCEL"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00B894),
                    foregroundColor: Colors.white
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    
                    // Show loading
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Row(
                          children: [
                            SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            ),
                            SizedBox(width: 12),
                            Text("Membuat file Excel..."),
                          ],
                        ),
                        backgroundColor: Color(0xFF6C5CE7),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    
                    // Generate Excel file
                    final targetDate = DateTime(selectedYear, selectedMonth);
                    final filePath = await ExcelService.exportToExcel(
                      provider: widget.provider,
                      month: targetDate,
                    );
                    
                    if (filePath != null) {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("File Excel berhasil dibuat & dibuka!"),
                          backgroundColor: const Color(0xFF00B894),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Gagal membuat file Excel"),
                          backgroundColor: Colors.redAccent,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                )
              ],
            );
          }
        );
      }
    );
  }

  void _onChartCategorySelected(String? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });
  }

  String _formatCurrency(double amount) {
    return "Rp ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  @override
  Widget build(BuildContext context) {
    final expenseData = widget.provider.getExpensePerCategory();
    final balance = widget.provider.totalBalance;
    final isDark = widget.provider.isDark;
    final textColor = Theme.of(context).colorScheme.onSurface;

    String centerLabel = "Total Saldo";
    String centerValue = _formatCurrency(balance);
    Color centerColor = textColor;

    if (_selectedCategoryId != null) {
      final cat = widget.provider.getCategoryByIdOrNull(_selectedCategoryId!);
      if (cat != null) {
        final amount = expenseData[cat.id] ?? 0;
        centerLabel = cat.name;
        centerValue = _formatCurrency(amount);
        centerColor = cat.color;
        if (cat.budget > 0) {
          final remaining = cat.budget - amount;
          centerLabel = remaining >= 0 ? "Sisa ${cat.name}" : "Over Budget";
          centerValue = _formatCurrency(remaining.abs());
          centerColor = remaining >= 0 ? const Color(0xFF00B894) : const Color(0xFFFF7675);
        }
      } else {
        _selectedCategoryId = null;
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(context),
                _buildDateNavigator(isDark),
                const SizedBox(height: 20),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return _buildChartWithCategories(
                        expenseData, 
                        isDark, 
                        centerLabel, 
                        centerValue, 
                        centerColor,
                        constraints,
                      );
                    },
                  ),
                ),
              ],
            ),
            // TransactionListSheet DULU (di bawah dalam z-order)
            TransactionListSheet(
              provider: widget.provider, 
              filterCategoryId: _selectedCategoryId,
              onTransactionTap: (item) => _showEditTransactionModal(context, item),
            ),
            // FAB TERAKHIR (di atas dalam z-order)
            Positioned(
              bottom: 120, // Naikkan agar tidak tertutup sheet
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildAnimatedFab(
                    label: "Keluar", 
                    amount: widget.provider.totalExpense, 
                    color: const Color(0xFFFF7675), 
                    icon: Icons.remove,
                    onTap: () => _showAddTransactionModal(context, TransactionType.expense)
                  ),
                  _buildAnimatedFab(
                    label: "Masuk", 
                    amount: widget.provider.totalIncome, 
                    color: const Color(0xFF00B894), 
                    icon: Icons.add,
                    onTap: () => _showAddTransactionModal(context, TransactionType.income)
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = widget.provider.isDark;
    final cardColor = Theme.of(context).cardColor;
    final iconColor = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: widget.provider.selectedAccountId == 'all' ? null : widget.provider.selectedAccountId,
                dropdownColor: cardColor,
                hint: Row(children: [Icon(Icons.account_balance_wallet, size: 18, color: iconColor), const SizedBox(width: 8), Text("Semua", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: iconColor))]),
                icon: Icon(Icons.keyboard_arrow_down, size: 18, color: iconColor),
                isDense: true,
                items: [
                   DropdownMenuItem(value: 'all', child: Text("Semua Dompet", style: TextStyle(fontSize: 14, color: iconColor))),
                   ...widget.provider.accounts.map((acc) => DropdownMenuItem(value: acc.id, child: Text(acc.name, style: TextStyle(fontSize: 14, color: iconColor))))
                ],
                onChanged: (val) => widget.provider.selectAccount(val ?? 'all'),
              ),
            ),
          ),
          const Spacer(),
          _buildIconButton(
            isDark ? Icons.light_mode : Icons.dark_mode, 
            () => widget.provider.toggleTheme(),
            context
          ),
          const SizedBox(width: 10),
          _buildIconButton(
            Icons.search, 
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen(provider: widget.provider))),
            context
          ),
          const SizedBox(width: 10),
          _buildIconButton(Icons.more_vert, () { 
             showModalBottomSheet(
               context: context, 
               backgroundColor: cardColor,
               builder: (ctx) => Wrap(
                 children: [
                   ListTile(
                     leading: Icon(Icons.category, color: iconColor), 
                     title: Text("Kelola Kategori", style: TextStyle(color: iconColor)),
                     onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => ManageCategoriesScreen(provider: widget.provider))); }
                   ),
                   ListTile(
                     leading: Icon(Icons.download, color: iconColor), 
                     title: Text("Ekspor Data Excel (CSV)", style: TextStyle(color: iconColor)),
                     onTap: () { Navigator.pop(ctx); _showExportDialog(); } // PANGGIL DIALOG BARU
                   ),
                 ],
               )
             );
          }, context),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap, BuildContext context) {
    final isDark = widget.provider.isDark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.1)),
        ),
        child: Icon(icon, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), size: 22),
      ),
    );
  }

  Widget _buildDateNavigator(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 50),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.grey[200],
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left, color: isDark ? Colors.white70 : Colors.black87), 
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => widget.provider.changeMonth(-1)
          ),
          Text(
            widget.provider.selectedMonthName.toUpperCase(),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1, color: isDark ? Colors.white : Colors.black87),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right, color: isDark ? Colors.white70 : Colors.black87), 
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => widget.provider.changeMonth(1)
          ),
        ],
      ),
    );
  }

  Widget _buildChartWithCategories(
    Map<String, double> expenseData, 
    bool isDark, 
    String centerLabel, 
    String centerValue, 
    Color centerColor,
    BoxConstraints constraints,
  ) {
    final categories = widget.provider.categories.where((c) => c.type == TransactionType.expense).toList();
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    // Calculate sizes
    final availableWidth = constraints.maxWidth;
    final availableHeight = constraints.maxHeight;
    final centerX = availableWidth / 2;
    final centerY = availableHeight / 2 - 20; // Offset up a bit
    
    // Chart size
    final chartSize = min(availableWidth * 0.5, availableHeight * 0.45);
    
    // Radius for category items (distance from center)
    final categoryRadius = chartSize / 2 + 65;
    
    // Icon size (the circular button)
    const iconSize = 50.0;
    
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // DONUT CHART at center
        Positioned(
          left: centerX - chartSize / 2,
          top: centerY - chartSize / 2,
          width: chartSize,
          height: chartSize,
          child: DonutChartWidget(
            data: expenseData,
            categories: widget.provider.categories,
            total: widget.provider.totalExpense,
            selectedCategoryId: _selectedCategoryId,
            onCategorySelected: _onChartCategorySelected,
          ),
        ),
        
        // CENTER LABEL
        Positioned(
          left: 0,
          right: 0,
          top: centerY - 30,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: GestureDetector(
              key: ValueKey(centerLabel),
              onTap: () => _onChartCategorySelected(null),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel.toUpperCase(),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    centerValue,
                    style: TextStyle(
                      color: centerColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        // CATEGORY ITEMS positioned at their chart segment
        // First, calculate cumulative angles for each category based on their data
        ...(() {
          // Only show categories that have data (amount > 0)
          // IMPORTANT: Sort by value DESCENDING to match donut_chart.dart sorting!
          final activeCategories = categories
              .where((c) => (expenseData[c.id] ?? 0) > 0)
              .toList()
              ..sort((a, b) => (expenseData[b.id] ?? 0).compareTo(expenseData[a.id] ?? 0));
          
          final total = widget.provider.totalExpense;
          
          if (total == 0) return <Widget>[];
          
          // Calculate start angle for each category
          // MUST match donut_chart.dart logic!
          double currentAngle = -pi / 2; // Start from top
          const gap = 0.05; // Same gap as donut_chart.dart
          
          return activeCategories.map((cat) {
            final amount = expenseData[cat.id] ?? 0;
            final sweepAngle = (amount / total) * 2 * pi;
            
            // Position at the MIDDLE of its segment
            // Account for gap: visual arc starts at currentAngle + gap/2
            // Visual arc length is sweepAngle - gap
            // So visual center is at: currentAngle + gap/2 + (sweepAngle - gap)/2
            // Which simplifies to: currentAngle + sweepAngle/2 (gaps cancel out!)
            final midAngle = currentAngle + (sweepAngle / 2);
            
            final x = centerX + categoryRadius * cos(midAngle) - iconSize / 2;
            final y = centerY + categoryRadius * sin(midAngle) - iconSize / 2;
            
            final isSelected = _selectedCategoryId == cat.id;
            final index = activeCategories.indexOf(cat);
            
            // Move to next segment - match donut_chart.dart (fullSweep only, no gap)
            currentAngle += sweepAngle;
          
          return AnimatedBuilder(
            animation: _gridAnimController,
            builder: (context, child) {
              final double start = (index / categories.length) * 0.5;
              final double end = (start + 0.4).clamp(0.0, 1.0);
              final curve = CurvedAnimation(
                parent: _gridAnimController,
                curve: Interval(start, end, curve: Curves.easeOut),
              );
              final animValue = curve.value.clamp(0.0, 1.0);
              
              return Positioned(
                left: x,
                top: y,
                width: iconSize,
                height: iconSize + 20,
                child: Transform.scale(
                  scale: animValue,
                  child: Opacity(
                    opacity: animValue,
                    child: GestureDetector(
                      onTap: () => amount > 0 ? _onChartCategorySelected(isSelected ? null : cat.id) : null,
                      onLongPress: () => _showSetBudgetDialog(context, cat),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: iconSize,
                            width: iconSize,
                            decoration: BoxDecoration(
                              color: isSelected ? cat.color : cardColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: cat.color.withOpacity(isSelected ? 0.4 : 0.0),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                                if (!isSelected)
                                  BoxShadow(
                                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                              ],
                              border: isSelected ? null : Border.all(
                                color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.15),
                              ),
                            ),
                            child: Icon(
                              cat.icon, 
                              color: isSelected ? Colors.white : cat.color, 
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cat.name,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }).toList(); })(),
      ],
    );
  }

  Widget _buildCategoryGrid(Map<String, double> expenseData, bool isDark) {
    final categories = widget.provider.categories.where((c) => c.type == TransactionType.expense).toList();
    
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 20,
        crossAxisSpacing: 15,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _gridAnimController,
          builder: (context, child) {
            final double start = (index / categories.length) * 0.5;
            final double end = (start + 0.4).clamp(0.0, 1.0);
            final curve = CurvedAnimation(
              parent: _gridAnimController,
              curve: Interval(start, end, curve: Curves.easeOut),
            );
            // Clamp value untuk memastikan dalam range 0.0-1.0
            final animValue = curve.value.clamp(0.0, 1.0);
            return Transform.scale(
              scale: animValue,
              child: Opacity(opacity: animValue, child: child),
            );
          },
          child: _buildCategoryItem(categories[index], expenseData, isDark),
        );
      },
    );
  }

  Widget _buildCategoryItem(Category cat, Map<String, double> expenseData, bool isDark) {
    final amount = expenseData[cat.id] ?? 0;
    final total = widget.provider.totalExpense;
    final percentage = total == 0 ? 0 : (amount / total * 100);
    final isSelected = _selectedCategoryId == cat.id;
    
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return GestureDetector(
      onTap: () => amount > 0 ? _onChartCategorySelected(isSelected ? null : cat.id) : null,
      onLongPress: () => _showSetBudgetDialog(context, cat),
      child: Column(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: isSelected ? cat.color : cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: cat.color.withOpacity(isSelected ? 0.4 : 0.0),
                  blurRadius: 15,
                  offset: const Offset(0, 8)
                ),
                if (!isSelected)
                   BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
              ],
              border: isSelected ? null : Border.all(color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.1)),
            ),
            child: Icon(cat.icon, color: isSelected ? Colors.white : cat.color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(cat.name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textColor), overflow: TextOverflow.ellipsis),
          if (amount > 0)
            Text("${percentage.toStringAsFixed(0)}%", style: TextStyle(fontSize: 10, color: cat.color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAnimatedFab({required String label, required double amount, required Color color, required IconData icon, required VoidCallback onTap}) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                Text(_formatCurrency(amount), style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// AddTransactionModal tetap sama seperti sebelumnya
class AddTransactionModal extends StatefulWidget {
  final TransactionType type;
  final WalletProvider provider;
  final VoidCallback onSubmit;
  final TransactionItem? editItem;

  const AddTransactionModal({
    super.key, 
    required this.type, 
    required this.provider,
    required this.onSubmit,
    this.editItem,
  });

  @override
  State<AddTransactionModal> createState() => _AddTransactionModalState();
}

class _AddTransactionModalState extends State<AddTransactionModal> {
  String _inputAmount = '0';
  String? _selectedCategoryId;
  String _selectedAccountId = 'acc1';
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.editItem != null) {
      String amt = widget.editItem!.amount.toString();
      if (amt.endsWith(".0")) amt = amt.substring(0, amt.length - 2);
      _inputAmount = amt;
      _selectedCategoryId = widget.editItem!.categoryId;
      _selectedAccountId = widget.editItem!.accountId;
      _selectedDate = widget.editItem!.date;
      _noteController.text = widget.editItem!.note ?? '';
    } else {
      if (widget.provider.selectedAccountId != 'all') {
        _selectedAccountId = widget.provider.selectedAccountId;
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _onKeypadTap(String value) {
    HapticFeedback.lightImpact(); 
    setState(() {
      if (_inputAmount == '0') _inputAmount = value;
      else if (_inputAmount.length < 12) _inputAmount += value;
    });
  }

  void _onBackspace() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_inputAmount.length > 1) {
        _inputAmount = _inputAmount.substring(0, _inputAmount.length - 1);
      } else {
        _inputAmount = '0';
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: widget.provider.isDark ? ThemeData.dark() : ThemeData.light().copyWith(
             colorScheme: ColorScheme.light(primary: widget.type == TransactionType.expense ? const Color(0xFFFF7675) : const Color(0xFF00B894)),
          ),
          child: child!,
        );
      }
    );
    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day, now.hour, now.minute);
      });
    }
  }

  void _submit() {
    if (_selectedCategoryId == null || double.parse(_inputAmount) <= 0) return;
    final newTx = TransactionItem(
      id: widget.editItem?.id ?? DateTime.now().toString(),
      amount: double.parse(_inputAmount),
      date: _selectedDate,
      categoryId: _selectedCategoryId!,
      note: _noteController.text.isNotEmpty ? _noteController.text : null,
      accountId: _selectedAccountId,
    );
    
    if (widget.editItem == null) {
      widget.provider.addTransaction(newTx);
    } else {
      widget.provider.updateTransaction(newTx);
    }
    widget.onSubmit();
    Navigator.pop(context);
  }

  String _formatDateDisplay(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) return "Hari Ini";
    const months = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Ags", "Sep", "Okt", "Nov", "Des"];
    return "${d.day} ${months[d.month - 1]} ${d.year}";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.provider.isDark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final secondaryBg = isDark ? Colors.white10 : Colors.grey[100];
    
    final color = widget.type == TransactionType.expense ? const Color(0xFFFF7675) : const Color(0xFF00B894);
    final availableCategories = widget.provider.categories.where((c) => c.type == widget.type).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(color: isDark ? Colors.grey[700] : Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(widget.editItem != null ? "Edit" : (widget.type == TransactionType.expense ? "Pengeluaran" : "Pemasukan"), 
                    style: TextStyle(color: Colors.grey[500], fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1)
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    child: Text(
                      "Rp $_inputAmount",
                      style: TextStyle(color: color, fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -1),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: _pickDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: secondaryBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isDark ? Colors.white12 : Colors.grey[300]!)
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today, size: 14, color: isDark ? Colors.grey[300] : Colors.grey[700]),
                                const SizedBox(width: 6),
                                Text(_formatDateDisplay(_selectedDate), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: secondaryBg, borderRadius: BorderRadius.circular(20)),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedAccountId,
                              dropdownColor: cardColor,
                              isDense: true,
                              icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                              items: widget.provider.accounts.map((acc) => DropdownMenuItem(value: acc.id, child: Text(acc.name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)))).toList(),
                              onChanged: (val) => setState(() => _selectedAccountId = val!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: availableCategories.length,
              itemBuilder: (ctx, i) {
                final cat = availableCategories[i];
                final isSelected = _selectedCategoryId == cat.id;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCategoryId = cat.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: 65,
                    decoration: BoxDecoration(
                      color: isSelected ? cat.color : secondaryBg,
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected ? null : Border.all(color: isDark ? Colors.white12 : Colors.grey[200]!),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cat.icon, color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : cat.color), size: 24),
                        const SizedBox(height: 4),
                        Text(cat.name, style: TextStyle(fontSize: 10, color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : Colors.grey[600]), fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis, maxLines: 1)
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
            child: TextField(
              controller: _noteController,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: "Tambah catatan...",
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.edit_note, color: Colors.grey[400]),
                filled: true,
                fillColor: secondaryBg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0)
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Expanded(child: Row(children: [_key('1', textColor), _key('2', textColor), _key('3', textColor)])),
                  Expanded(child: Row(children: [_key('4', textColor), _key('5', textColor), _key('6', textColor)])),
                  Expanded(child: Row(children: [_key('7', textColor), _key('8', textColor), _key('9', textColor)])),
                  Expanded(child: Row(children: [
                    _key('.', textColor, icon: Icons.circle, iconSize: 8), 
                    _key('0', textColor), 
                    _actionKey(Icons.backspace_outlined, _onBackspace, textColor)
                  ])),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedCategoryId != null ? color : (isDark ? Colors.white10 : Colors.grey[300]),
                  elevation: _selectedCategoryId != null ? 8 : 0,
                  shadowColor: color.withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _selectedCategoryId != null ? _submit : null,
                child: const Text("SIMPAN TRANSAKSI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _key(String label, Color textColor, {IconData? icon, double iconSize = 24}) {
    return Expanded(
      child: InkWell(
        onTap: () => _onKeypadTap(label),
        borderRadius: BorderRadius.circular(30),
        child: Center(
          child: icon != null 
            ? Icon(icon, size: iconSize, color: textColor)
            : Text(label, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: textColor)),
        ),
      ),
    );
  }

  Widget _actionKey(IconData icon, VoidCallback onTap, Color textColor) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Center(
          child: Icon(icon, size: 24, color: textColor.withOpacity(0.7)),
        ),
      ),
    );
  }
}