import 'package:flutter/material.dart';
import '../core/utils/currency_formatter.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';

class TransactionListSheet extends StatefulWidget {
  final WalletProvider provider;
  final Function(TransactionItem) onTransactionTap;
  final String? filterCategoryId;

  // Static reference to current state for accessing from outside
  static _TransactionListSheetState? _currentState;

  const TransactionListSheet({
    super.key,
    required this.provider,
    required this.onTransactionTap,
    this.filterCategoryId,
  });

  // Static method to collapse the sheet from anywhere
  static void collapseSheet() {
    _currentState?._collapseSheet();
  }

  // Static getter to check if sheet is expanded
  static bool get isExpanded => _currentState?._isExpanded ?? false;

  @override
  State<TransactionListSheet> createState() => _TransactionListSheetState();
}

class _TransactionListSheetState extends State<TransactionListSheet> {
  bool _sortByAmount = false;
  final DraggableScrollableController _sheetController = DraggableScrollableController();
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    // Register this state for static access
    TransactionListSheet._currentState = this;
    // Listen to sheet position changes to sync _isExpanded state
    _sheetController.addListener(_onSheetPositionChanged);
  }

  void _onSheetPositionChanged() {
    // Update _isExpanded based on actual sheet position
    final currentSize = _sheetController.size;
    final shouldBeExpanded = currentSize > 0.4;
    if (_isExpanded != shouldBeExpanded) {
      setState(() {
        _isExpanded = shouldBeExpanded;
      });
    }
  }

  @override
  void dispose() {
    // Clear static reference
    TransactionListSheet._currentState = null;
    _sheetController.removeListener(_onSheetPositionChanged);
    _sheetController.dispose();
    super.dispose();
  }

  void _toggleSheet() {
    // Use current actual position to determine direction
    final currentSize = _sheetController.size;
    if (currentSize > 0.3) {
      // Currently expanded, collapse it
      _collapseSheet();
    } else {
      // Currently collapsed, expand it
      _sheetController.animateTo(
        0.75,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _collapseSheet() {
    _sheetController.animateTo(
      0.12,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    var txList = widget.provider.filteredTransactions;
    
    if (widget.filterCategoryId != null) {
      txList = txList.where((tx) => tx.categoryId == widget.filterCategoryId).toList();
    }

    final sortedTransactions = List<TransactionItem>.from(txList);
    
    if (_sortByAmount) {
      sortedTransactions.sort((a, b) => b.amount.compareTo(a.amount));
    } else {
      sortedTransactions.sort((a, b) => b.date.compareTo(a.date));
    }

    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.12, 
      minChildSize: 0.12,    
      maxChildSize: 0.75,   
      builder: (context, scrollController) {
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).colorScheme.onSurface;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black38 : Colors.black26,
                blurRadius: 10,
                offset: const Offset(0, -5),
              )
            ],
          ),
          child: Column(
            children: [
              // Tappable Header Area
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _toggleSheet,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.only(top: 12, bottom: 8, left: 16, right: 16),
                    child: Column(
                      children: [
                        // Drag Handle
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[600] : Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Header with title and sorting
                        Row(
                          children: [
                            Icon(
                              _isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                              size: 20,
                              color: const Color(0xFF6C5CE7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Riwayat Transaksi',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: textColor,
                                    ),
                                  ),
                                  Text(
                                    '${sortedTransactions.length} transaksi • ${widget.provider.dateFilterLabel}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: textColor.withValues(alpha: 0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Sorting toggle button
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _sortByAmount = !_sortByAmount;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _sortByAmount 
                                    ? const Color(0xFF6C5CE7).withValues(alpha: 0.1)
                                    : (isDark ? Colors.white10 : Colors.grey[100]),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _sortByAmount 
                                      ? const Color(0xFF6C5CE7)
                                      : Colors.transparent,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _sortByAmount ? Icons.sort : Icons.access_time,
                                      size: 14,
                                      color: _sortByAmount 
                                        ? const Color(0xFF6C5CE7)
                                        : textColor.withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _sortByAmount ? 'Terbesar' : 'Terbaru',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _sortByAmount 
                                          ? const Color(0xFF6C5CE7)
                                          : textColor.withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Expanded(
                child: sortedTransactions.isEmpty 
                ? SingleChildScrollView(
                    controller: scrollController,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.receipt_long, size: 40, color: textColor.withValues(alpha: 0.2)),
                          const SizedBox(height: 8),
                          Text(
                            'Tidak ada transaksi',
                            style: TextStyle(color: textColor.withValues(alpha: 0.5), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: sortedTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = sortedTransactions[index];
                      final cat = widget.provider.getCategoryByIdOrNull(tx.categoryId);
                      if (cat == null) return const SizedBox.shrink();

                      final isExpense = cat.type == TransactionType.expense;
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: cat.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(cat.icon, color: cat.color, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    (tx.note == null || tx.note!.isEmpty)
                                      ? _formatDate(tx.date)
                                      : '${tx.note} • ${_formatDate(tx.date)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textColor.withValues(alpha: 0.5),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${isExpense ? '-' : '+'}${CurrencyFormatter.format(tx.amount)}',
                              style: TextStyle(
                                color: isExpense ? const Color(0xFFFF7675) : const Color(0xFF00B894),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    if (dateOnly == today) {
      return 'Hari ini';
    } else if (dateOnly == yesterday) {
      return 'Kemarin';
    } else {
      return '${date.day} ${_monthName(date.month)}';
    }
  }

  String _monthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }
}
