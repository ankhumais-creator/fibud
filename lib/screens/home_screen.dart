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
                const SizedBox(height: 16),
                // Goal card
                _buildGoalCard(isDark),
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
    final centerY = availableHeight / 2 - 100; // Move chart closer to top
    
    // Chart size
    final chartSize = min(availableWidth * 0.50, availableHeight * 0.45);
    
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

  Widget _buildGoalCard(bool isDark) {
    // Check if there's no goal set
    if (!widget.provider.hasGoal) {
      return _buildEmptyGoalCard(isDark);
    }

    final goalName = widget.provider.goalName;
    final goalTarget = widget.provider.goalTargetAmount;
    final goalSaved = widget.provider.goalSavedAmount;
    final progress = widget.provider.goalProgress;
    final isComplete = progress >= 1.0;

    // Wrapper with glow effect for 100% completion
    if (isComplete) {
      return _GlowingGoalCard(
        isDark: isDark,
        goalName: goalName,
        goalTarget: goalTarget,
        goalSaved: goalSaved,
        progress: progress,
        onTap: _showGoalManagerDialog,
        onCelebrate: () {
          widget.provider.clearGoal();
          setState(() {});
        },
        formatCurrency: _formatCompactCurrency,
        buildShimmer: _buildShimmerEffect,
      );
    }

    return GestureDetector(
      onTap: _showGoalManagerDialog,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D3436) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: _buildGoalCardContent(isDark, goalName, goalTarget, goalSaved, progress),
      ),
    );
  }

  Widget _buildGoalCardContent(bool isDark, String goalName, double goalTarget, double goalSaved, double progress) {
    final isComplete = progress >= 1.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Animated icon with pulse effect
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.0),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeInOut,
              builder: (context, scale, child) {
                final iconColor = isComplete 
                  ? const Color(0xFFFFD700)
                  : Color.lerp(const Color(0xFFFF6B6B), const Color(0xFF00B894), progress)!;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isComplete ? Icons.emoji_events : Icons.stars_rounded, 
                      color: iconColor,
                      size: 20
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isComplete)
                    Text(
                      "🎉 TARGET TERCAPAI!",
                      style: TextStyle(
                        fontSize: 10,
                        color: const Color(0xFFFFD700),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  if (isComplete) const SizedBox(height: 2),
                  Text(
                    goalName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF2D3436),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Animated percentage badge
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (context, animatedProgress, child) {
                final progressColor = isComplete 
                  ? const Color(0xFFFFD700)
                  : Color.lerp(const Color(0xFFFF6B6B), const Color(0xFF00B894), animatedProgress)!;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: progressColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${(animatedProgress * 100).toInt()}%",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: progressColor,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Animated Progress Bar with shimmer
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                // Background track
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                // Animated progress fill
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedProgress, child) {
                    final progressColor = isComplete 
                      ? const Color(0xFFFFD700)
                      : Color.lerp(const Color(0xFFFF6B6B), const Color(0xFF00B894), animatedProgress)!;
                    final progressColorLight = isComplete 
                      ? const Color(0xFFFFA500)
                      : Color.lerp(const Color(0xFFFFE66D), const Color(0xFF00B894), animatedProgress)!;
                    
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Stack(
                        children: [
                          // Main progress bar
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 8,
                            width: constraints.maxWidth * animatedProgress,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [progressColor, progressColorLight],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: progressColor.withOpacity(0.5),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          // Shimmer effect
                          if (animatedProgress > 0)
                            _buildShimmerEffect(constraints.maxWidth * animatedProgress, progressColor),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        // Animated text values
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOut,
          builder: (context, opacity, child) {
            return Opacity(
              opacity: opacity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Terkumpul: ${_formatCompactCurrency(goalSaved)}",
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? Colors.grey[500] : Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "Target: ${_formatCompactCurrency(goalTarget)}",
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? Colors.grey[500] : Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyGoalCard(bool isDark) {
    return GestureDetector(
      onTap: _showCreateGoalDialog,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D3436) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.2),
            width: 1.5,
            style: BorderStyle.solid,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_task_rounded,
                color: Color(0xFF6C5CE7),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Belum ada target",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Tap untuk buat target tabungan baru",
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "+ Buat",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateGoalDialog() {
    final nameController = TextEditingController();
    final targetController = TextEditingController();
    final isDark = widget.provider.isDark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2D3436) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.stars_rounded, color: Color(0xFF6C5CE7), size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              "Buat Target Tabungan",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: "Nama Target",
                hintText: "Contoh: iPhone 16, Liburan Bali...",
                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
                labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                filled: true,
                fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                prefixIcon: Icon(Icons.flag_rounded, color: isDark ? Colors.grey[400] : Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: "Target Jumlah (Rp)",
                hintText: "Contoh: 10000000",
                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
                labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                filled: true,
                fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                prefixIcon: Icon(Icons.attach_money, color: isDark ? Colors.grey[400] : Colors.grey),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.blue.withOpacity(0.1) : Colors.blue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.blue[400], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Tentukan target yang realistis dan motivatif!",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue[400],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Batal", style: TextStyle(color: Colors.grey[500])),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.check, size: 18),
            label: const Text("Buat Target"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final name = nameController.text.trim();
              final target = double.tryParse(targetController.text) ?? 0;
              
              if (name.isNotEmpty && target > 0) {
                widget.provider.updateGoal(name: name, target: target, saved: 0);
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Target \"$name\" berhasil dibuat! 🎯"),
                    backgroundColor: const Color(0xFF6C5CE7),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }


  Widget _buildShimmerEffect(double width, Color baseColor) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -1.0, end: 2.0),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeInOut,
      builder: (context, shimmerPosition, child) {
        return Container(
          height: 8,
          width: width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(
              begin: Alignment(shimmerPosition - 1, 0),
              end: Alignment(shimmerPosition, 0),
              colors: [
                Colors.transparent,
                Colors.white.withOpacity(0.4),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
      onEnd: () {
        // The shimmer will play once on load
      },
    );
  }


  String _formatCompactCurrency(double amount) {
    if (amount >= 1000000) {
      return "Rp ${(amount / 1000000).toStringAsFixed(1)}jt";
    } else if (amount >= 1000) {
      return "Rp ${(amount / 1000).toStringAsFixed(0)}rb";
    }
    return "Rp ${amount.toInt()}";
  }

  void _showGoalManagerDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _GoalManagerSheet(
        provider: widget.provider,
        onUpdate: () => setState(() {}),
      ),
    );
  }
}

// Goal Manager Sheet - Full CRUD for goals
class _GoalManagerSheet extends StatefulWidget {
  final WalletProvider provider;
  final VoidCallback onUpdate;

  const _GoalManagerSheet({
    required this.provider,
    required this.onUpdate,
  });

  @override
  State<_GoalManagerSheet> createState() => _GoalManagerSheetState();
}

class _GoalManagerSheetState extends State<_GoalManagerSheet> {
  late TextEditingController _nameController;
  late TextEditingController _targetController;
  late TextEditingController _savedController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.provider.goalName);
    _targetController = TextEditingController(text: widget.provider.goalTargetAmount.toInt().toString());
    _savedController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    return "Rp ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  void _addSaving() {
    final amount = double.tryParse(_savedController.text) ?? 0;
    if (amount != 0) {
      final currentSaved = widget.provider.goalSavedAmount;
      widget.provider.updateGoal(saved: currentSaved + amount);
      _savedController.clear();
      widget.onUpdate();
      setState(() {});
    }
  }

  void _saveEdit() {
    final name = _nameController.text.trim();
    final target = double.tryParse(_targetController.text) ?? widget.provider.goalTargetAmount;
    
    if (name.isNotEmpty && target > 0) {
      widget.provider.updateGoal(name: name, target: target);
      widget.onUpdate();
      setState(() => _isEditing = false);
    }
  }

  void _resetGoal() {
    final isDark = widget.provider.isDark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2D3436) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Kelola Target",
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Pilih aksi yang ingin dilakukan:",
              style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            // Create New Goal Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_task, size: 18),
                label: const Text("Buat Target Baru"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C5CE7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _showNewGoalDialog();
                },
              ),
            ),
            const SizedBox(height: 10),
            // Delete Goal Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text("Hapus Target"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _confirmDeleteGoal();
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteGoal() {
    final isDark = widget.provider.isDark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2D3436) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
            const SizedBox(width: 10),
            Text(
              "Hapus Target?",
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
          ],
        ),
        content: Text(
          "Target \"${widget.provider.goalName}\" akan dihapus beserta semua progressnya. Tindakan ini tidak dapat dibatalkan.",
          style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              widget.provider.clearGoal();
              widget.onUpdate();
              Navigator.pop(ctx);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Target berhasil dihapus"),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text("Ya, Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showNewGoalDialog() {
    final newNameController = TextEditingController();
    final newTargetController = TextEditingController();
    final isDark = widget.provider.isDark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2D3436) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.add_task, color: Color(0xFF6C5CE7)),
            const SizedBox(width: 10),
            Text("Target Baru", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newNameController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: "Nama Target",
                hintText: "Contoh: iPhone 16 Pro",
                labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                filled: true,
                fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                prefixIcon: Icon(Icons.stars, color: isDark ? Colors.grey[400] : Colors.grey),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newTargetController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                labelText: "Target Jumlah (Rp)",
                hintText: "Contoh: 25000000",
                labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                filled: true,
                fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                prefixIcon: Icon(Icons.attach_money, color: isDark ? Colors.grey[400] : Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final name = newNameController.text.trim();
              final target = double.tryParse(newTargetController.text) ?? 0;
              
              if (name.isNotEmpty && target > 0) {
                widget.provider.updateGoal(name: name, target: target, saved: 0);
                _nameController.text = name;
                _targetController.text = target.toInt().toString();
                widget.onUpdate();
                Navigator.pop(ctx);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Target baru \"$name\" berhasil dibuat! 🎯"),
                    backgroundColor: const Color(0xFF6C5CE7),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text("Buat Target", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.provider.isDark;
    final progress = widget.provider.goalProgress;
    final isComplete = progress >= 1.0;
    final progressColor = isComplete 
      ? const Color(0xFFFFD700) 
      : Color.lerp(const Color(0xFFFF6B6B), const Color(0xFF00B894), progress)!;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D3436) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: progressColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isComplete ? Icons.emoji_events : Icons.stars_rounded,
                      color: progressColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Kelola Target",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        Text(
                          isComplete ? "🎉 Target tercapai!" : "${(progress * 100).toInt()}% tercapai",
                          style: TextStyle(
                            fontSize: 13,
                            color: progressColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _isEditing = !_isEditing),
                    icon: Icon(
                      _isEditing ? Icons.close : Icons.edit,
                      color: isDark ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Goal Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                  border: isComplete ? Border.all(color: const Color(0xFFFFD700).withOpacity(0.5), width: 2) : null,
                ),
                child: _isEditing ? _buildEditForm(isDark) : _buildInfoDisplay(isDark, progressColor),
              ),
              const SizedBox(height: 20),

              // Quick Add Savings Section (only if not complete)
              if (!isComplete && !_isEditing) ...[
                Text(
                  "Tambah Setoran",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _savedController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          hintText: "Masukkan jumlah...",
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.grey[200],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          prefixText: "Rp ",
                          prefixStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _addSaving,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00B894),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "💡 Gunakan angka negatif untuk mengurangi",
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
                const SizedBox(height: 20),
              ],

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _resetGoal,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text("Target Baru"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text("Selesai"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C5CE7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoDisplay(bool isDark, Color progressColor) {
    return Column(
      children: [
        // Goal Name & Progress
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.provider.goalName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${_formatCurrency(widget.provider.goalSavedAmount)} / ${_formatCurrency(widget.provider.goalTargetAmount)}",
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: progressColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${(widget.provider.goalProgress * 100).toInt()}%",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: progressColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: widget.provider.goalProgress,
            minHeight: 10,
            backgroundColor: isDark ? Colors.grey[700] : Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Sisa: ${_formatCurrency((widget.provider.goalTargetAmount - widget.provider.goalSavedAmount).abs())}",
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
            if (widget.provider.goalProgress >= 1.0)
              const Text(
                "🎉 Selamat!",
                style: TextStyle(fontSize: 11, color: Color(0xFFFFD700)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEditForm(bool isDark) {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            labelText: "Nama Target",
            labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
            filled: true,
            fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _targetController,
          keyboardType: TextInputType.number,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: InputDecoration(
            labelText: "Target Jumlah (Rp)",
            labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
            filled: true,
            fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _saveEdit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Simpan Perubahan", style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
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

  Widget _buildGoalCard(bool isDark) {
    final goalName = widget.provider.goalName;
    final goalTarget = widget.provider.goalTargetAmount;
    final goalSaved = widget.provider.goalSavedAmount;
    final progress = widget.provider.goalProgress;

    return GestureDetector(
      onTap: _showGoalManagerDialog,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D3436) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C5CE7).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.stars_rounded, color: Color(0xFF6C5CE7), size: 20),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "TARGET BULAN INI",
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      goalName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF2D3436),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00B894).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${(progress * 100).toInt()}%",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00B894),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Stack(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[700] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C5CE7), Color(0xFFa29bfe)],
                      ),
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C5CE7).withOpacity(0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Terkumpul: ${_formatCompactCurrency(goalSaved)}",
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "Target: ${_formatCompactCurrency(goalTarget)}",
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatCompactCurrency(double amount) {
    if (amount >= 1000000) {
      return "Rp ${(amount / 1000000).toStringAsFixed(1)}jt";
    } else if (amount >= 1000) {
      return "Rp ${(amount / 1000).toStringAsFixed(0)}rb";
    }
    return "Rp ${amount.toInt()}";
  }

  void _showGoalManagerDialog() {
    final _amountController = TextEditingController();
    showDialog(
      context: context, 
      builder: (context) {
        final isDark = widget.provider.isDark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF2D3436) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Kelola Target", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.provider.goalName, 
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF6C5CE7)
                )
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  labelText: "Tambah Setoran (Rp)",
                  labelStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF636E72).withOpacity(0.3) : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Masukkan angka positif untuk menambah, negatif untuk mengurangi.",
                style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                textAlign: TextAlign.center,
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C5CE7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final amount = double.tryParse(_amountController.text) ?? 0;
                if (amount != 0) {
                  final currentSaved = widget.provider.goalSavedAmount;
                  widget.provider.updateGoal(saved: currentSaved + amount);
                  Navigator.pop(context);
                }
              },
              child: const Text("SIMPAN", style: TextStyle(color: Colors.white)),
            )
          ],
        );
      }
    );
  }
}

// Glowing Goal Card Widget for 100% completion celebration
class _GlowingGoalCard extends StatefulWidget {
  final bool isDark;
  final String goalName;
  final double goalTarget;
  final double goalSaved;
  final double progress;
  final VoidCallback onTap;
  final VoidCallback onCelebrate;
  final String Function(double) formatCurrency;
  final Widget Function(double, Color) buildShimmer;

  const _GlowingGoalCard({
    required this.isDark,
    required this.goalName,
    required this.goalTarget,
    required this.goalSaved,
    required this.progress,
    required this.onTap,
    required this.onCelebrate,
    required this.formatCurrency,
    required this.buildShimmer,
  });

  @override
  State<_GlowingGoalCard> createState() => _GlowingGoalCardState();
}

class _GlowingGoalCardState extends State<_GlowingGoalCard> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  
  // Celebration animation controllers
  AnimationController? _celebrationController;
  Animation<double>? _explodeAnimation;
  Animation<double>? _fadeAnimation;
  
  bool _isCelebrating = false;
  List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    _glowController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _celebrationController?.dispose();
    super.dispose();
  }

  void _startCelebration() {
    if (_isCelebrating) return;
    
    setState(() {
      _isCelebrating = true;
      _particles = _generateParticles();
    });

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _explodeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _celebrationController!,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _celebrationController!,
        curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
      ),
    );

    _celebrationController!.addListener(() {
      setState(() {});
    });

    _celebrationController!.forward().then((_) {
      widget.onCelebrate();
    });
  }

  List<_Particle> _generateParticles() {
    final random = Random();
    final colors = [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFFFA500), // Orange
      const Color(0xFFFF6B6B), // Red
      const Color(0xFF00B894), // Green
      const Color(0xFF6C5CE7), // Purple
      const Color(0xFF74B9FF), // Blue
      const Color(0xFFFF85C0), // Pink
      const Color(0xFFFFEB3B), // Yellow
    ];
    
    // Generate 80 particles for big fireworks
    return List.generate(80, (index) {
      final angle = (index * 4.5) * 3.14159 / 180; // More spread
      final speed = 150.0 + random.nextDouble() * 250; // Higher speed
      final randomFactor = 0.7 + random.nextDouble() * 0.6;
      return _Particle(
        x: (random.nextDouble() - 0.5) * 40, // Random start position
        y: (random.nextDouble() - 0.5) * 20,
        vx: cos(angle) * speed * randomFactor,
        vy: sin(angle) * speed * randomFactor - 100, // Shoot up more
        color: colors[random.nextInt(colors.length)],
        size: 4.0 + random.nextDouble() * 10.0, // Varied sizes
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCelebrating) {
      return _buildCelebrationView();
    }
    
    // Use RepaintBoundary to isolate glow repaints
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          final pulseValue = _glowAnimation.value;
          
          return GestureDetector(
            onTap: _startCelebration,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.isDark ? const Color(0xFF2D3436) : Colors.white,
                    widget.isDark 
                      ? Color.lerp(const Color(0xFF2D3436), const Color(0xFFFFD700), pulseValue * 0.2)!
                      : Color.lerp(Colors.white, const Color(0xFFFFD700), pulseValue * 0.15)!,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Color.lerp(
                    const Color(0xFFFFD700).withOpacity(0.4),
                    const Color(0xFFFFD700),
                    pulseValue,
                  )!,
                  width: 2, // Fixed width to prevent layout shift
                ),
                // Use fixed spreadRadius to prevent layout shifts
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.3 + (pulseValue * 0.4)),
                    blurRadius: 15 + (pulseValue * 20),
                    spreadRadius: 0, // Fixed spread to prevent layout shift
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: const Color(0xFFFFA500).withOpacity(0.2 + (pulseValue * 0.3)),
                    blurRadius: 30 + (pulseValue * 15),
                    spreadRadius: 0, // Fixed spread to prevent layout shift
                  ),
                  BoxShadow(
                    color: const Color(0xFFFFE066).withOpacity(pulseValue * 0.3),
                    blurRadius: 40,
                    spreadRadius: 0, // Fixed spread to prevent layout shift
                  ),
                ],
              ),
              child: _buildContent(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCelebrationView() {
    final progress = _explodeAnimation?.value ?? 0.0;
    final fade = _fadeAnimation?.value ?? 1.0;
    final screenSize = MediaQuery.of(context).size;
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height * 0.3; // Explosion center near top
    
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Fullscreen overlay for particles
        Positioned.fill(
          child: IgnorePointer(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Dark overlay that fades in
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(progress * 0.3),
                  ),
                ),
                // Particles spreading across the screen
                ..._particles.map((particle) {
                  final x = centerX + particle.x + particle.vx * progress * 2;
                  final y = centerY + particle.y + particle.vy * progress * 2 + (200 * progress * progress); // Gravity
                  return Positioned(
                    left: x,
                    top: y,
                    child: Opacity(
                      opacity: ((1.0 - progress * 0.8)).clamp(0.0, 1.0),
                      child: Transform.rotate(
                        angle: progress * 6.28 * (particle.size / 8),
                        child: Container(
                          width: particle.size * (1 + progress * 0.5),
                          height: particle.size * (1 + progress * 0.5),
                          decoration: BoxDecoration(
                            color: particle.color,
                            shape: particle.size > 10 ? BoxShape.rectangle : BoxShape.circle,
                            borderRadius: particle.size > 10 ? BorderRadius.circular(2) : null,
                            boxShadow: [
                              BoxShadow(
                                color: particle.color.withOpacity(0.7),
                                blurRadius: 8 + (progress * 10),
                                spreadRadius: progress * 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
        // The goal card placeholder with celebration text
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          child: Opacity(
            opacity: fade,
            child: Transform.scale(
              scale: 1.0 + (progress * 0.5),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFFFFD700),
                      const Color(0xFFFFA500),
                      const Color(0xFFFF6B6B),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withOpacity(0.6),
                      blurRadius: 40 * progress,
                      spreadRadius: 20 * progress,
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "🎉🎊🏆🎊🎉",
                        style: TextStyle(fontSize: 24 + (progress * 8)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "TARGET TERCAPAI!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    const goldColor = Color(0xFFFFD700);
    const orangeColor = Color(0xFFFFA500);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Trophy icon with glow
            AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        goldColor.withOpacity(0.3 + (_glowAnimation.value * 0.2)),
                        goldColor.withOpacity(0.1),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: goldColor.withOpacity(_glowAnimation.value * 0.5),
                        blurRadius: 10,
                        spreadRadius: 0, // Fixed to prevent layout shift
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.emoji_events, 
                    color: goldColor,
                    size: 22
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Text(
                      "🎉 TARGET TERCAPAI!",
                      style: TextStyle(
                        fontSize: 10,
                        color: Color.lerp(goldColor, orangeColor, _glowAnimation.value),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        shadows: [
                          Shadow(
                            color: goldColor.withOpacity(_glowAnimation.value * 0.5),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 2),
                Text(
                  widget.goalName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : const Color(0xFF2D3436),
                  ),
                ),
              ],
            ),
            const Spacer(),
            // 100% badge with glow
            AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        goldColor.withOpacity(0.2 + (_glowAnimation.value * 0.15)),
                        orangeColor.withOpacity(0.2 + (_glowAnimation.value * 0.1)),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: goldColor.withOpacity(0.5 + (_glowAnimation.value * 0.5)),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: goldColor.withOpacity(_glowAnimation.value * 0.4),
                        blurRadius: 8,
                        spreadRadius: 0, // Fixed to prevent layout shift
                      ),
                    ],
                  ),
                  child: Text(
                    "100%",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: goldColor,
                      shadows: [
                        Shadow(
                          color: goldColor.withOpacity(_glowAnimation.value * 0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Full golden progress bar
        Stack(
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: widget.isDark ? Colors.grey[700] : Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, child) {
                return Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        goldColor,
                        Color.lerp(goldColor, orangeColor, _glowAnimation.value)!,
                        goldColor,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: goldColor.withOpacity(0.5 + (_glowAnimation.value * 0.3)),
                        blurRadius: 8 + (_glowAnimation.value * 8),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                );
              },
            ),
            // Continuous shimmer for celebration
            TweenAnimationBuilder<double>(
              tween: Tween(begin: -1.0, end: 2.0),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.linear,
              builder: (context, shimmerPos, child) {
                return Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      begin: Alignment(shimmerPos - 1, 0),
                      end: Alignment(shimmerPos, 0),
                      colors: [
                        Colors.transparent,
                        Colors.white.withOpacity(0.6),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                );
              },
              onEnd: () {
                if (mounted) setState(() {});
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Terkumpul: ${widget.formatCurrency(widget.goalSaved)}",
              style: TextStyle(
                fontSize: 10,
                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              "Target: ${widget.formatCurrency(widget.goalTarget)}",
              style: TextStyle(
                fontSize: 10,
                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Particle class for celebration animation
class _Particle {
  final double x;
  final double y;
  final double vx;
  final double vy;
  final Color color;
  final double size;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
  });
}