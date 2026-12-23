import 'package:flutter/material.dart';
import '../core/utils/currency_formatter.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';
import '../services/kabar_versi.dart';
import '../widgets/dialogs/popup_donasi.dart';
import '../widgets/home/baris_kabar_versi.dart';
import '../widgets/dialogs/add_transaction_modal.dart';
import '../widgets/dialogs/budget_dialog.dart';
import '../widgets/dialogs/create_goal_dialog.dart';
import '../widgets/dialogs/export_dialog.dart';
import '../widgets/goal/goal_card.dart';
import '../widgets/goal/goal_manager_sheet.dart';
import '../widgets/home/app_header.dart';
import '../widgets/home/chart_with_categories.dart';
import '../widgets/home/date_navigator.dart';
import '../widgets/home/action_fabs.dart';
import '../widgets/home/settings_drawer.dart';
import '../widgets/transaction_list.dart';

/// Main home screen of the FiBud app
class HomeScreen extends StatefulWidget {
  final WalletProvider provider;

  const HomeScreen({super.key, required this.provider});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedCategoryId;
  late AnimationController _gridAnimController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final PopupDonasi _popupDonasi = PopupDonasi();
  String? _versiBaru;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderUpdate);

    _gridAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _gridAnimController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) => _cobaPopup());
    _cekVersi();
  }

  void _cobaPopup() {
    if (!mounted) return;
    _popupDonasi.coba(
      context,
      widget.provider.settingsBox,
      adaYangTerbuka: (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) || TransactionListSheet.isExpanded,
    );
  }

  Future<void> _cekVersi() async {
    final versi = await cekVersiBaru(widget.provider.settingsBox);
    if (!mounted || versi == null) return;
    setState(() => _versiBaru = versi);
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

  // --- Transaction Modal Handlers ---
  void _showAddTransactionModal(BuildContext context, TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTransactionModal(
        type: type,
        provider: widget.provider,
        onSubmit: () => setState(() {}),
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
        onSubmit: () => setState(() {}),
      ),
    );
  }

  // --- Dialog Handlers ---
  void _showExportDialog() {
    TransactionListSheet.collapseSheet();
    ExportDialog.show(context, provider: widget.provider);
  }

  void _showSetBudgetDialog(Category category) {
    TransactionListSheet.collapseSheet();
    BudgetDialog.show(
      context,
      category: category,
      provider: widget.provider,
    );
  }

  void _showCreateGoalDialog() {
    TransactionListSheet.collapseSheet();
    CreateGoalDialog.show(
      context,
      provider: widget.provider,
      onGoalCreated: () => setState(() {}),
    );
  }

  void _showGoalManagerDialog() {
    TransactionListSheet.collapseSheet();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GoalManagerSheet(
        provider: widget.provider,
        onUpdate: () => setState(() {}),
      ),
    );
  }

  // --- Chart Category Selection ---
  void _onChartCategorySelected(String? categoryId) {
    TransactionListSheet.collapseSheet();
    setState(() {
      _selectedCategoryId = categoryId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final expenseData = widget.provider.getExpensePerCategory();
    final balance = widget.provider.totalBalance;
    final isDark = widget.provider.isDark;
    final textColor = Theme.of(context).colorScheme.onSurface;

    // Determine center label based on selection
    String centerLabel = widget.provider.balanceLabel;
    String centerValue = CurrencyFormatter.format(balance);
    Color centerColor = textColor;

    if (_selectedCategoryId != null) {
      final cat = widget.provider.getCategoryByIdOrNull(_selectedCategoryId!);
      if (cat != null) {
        final amount = expenseData[cat.id] ?? 0;
        centerLabel = cat.name;
        centerValue = CurrencyFormatter.format(amount);
        centerColor = cat.color;
        if (cat.budget > 0) {
          final remaining = cat.budget - amount;
          centerLabel = remaining >= 0 ? 'Sisa ${cat.name}' : 'Lewat anggaran';
          centerValue = CurrencyFormatter.format(remaining.abs());
          centerColor = remaining >= 0
              ? const Color(0xFF00B894)
              : const Color(0xFFFF7675);
        }
      } else {
        _selectedCategoryId = null;
      }
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      onEndDrawerChanged: (terbuka) {
        if (!terbuka) _cobaPopup();
      },
      endDrawer: SettingsDrawer(
        provider: widget.provider,
        onExportTap: _showExportDialog,
      ),
      body: SafeArea(
        bottom: true,
        child: Stack(
          children: [
            // Wrap background in GestureDetector to close sheet when tapping outside
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                // Collapse sheet when tapping on background area
                if (TransactionListSheet.isExpanded) {
                  TransactionListSheet.collapseSheet();
                }
              },
              child: Column(
                children: [
                  AppHeader(
                    provider: widget.provider,
                    onExportTap: _showExportDialog,
                    onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                  ),
                  if (_versiBaru != null)
                    BarisKabarVersi(
                      versi: _versiBaru!,
                      onTutup: () {
                        tutupKabarVersi(widget.provider.settingsBox, _versiBaru!);
                        setState(() => _versiBaru = null);
                      },
                    ),
                  DateNavigator(
                    provider: widget.provider,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 16),
                  // Goal card
                  GoalCard(
                    provider: widget.provider,
                    isDark: isDark,
                    onTap: _showGoalManagerDialog,
                    onCreateGoal: _showCreateGoalDialog,
                    onCelebrate: () {
                      widget.provider.clearGoal();
                      setState(() {});
                    },
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return ChartWithCategories(
                          expenseData: expenseData,
                          isDark: isDark,
                          centerLabel: centerLabel,
                          centerValue: centerValue,
                          centerColor: centerColor,
                          constraints: constraints,
                          provider: widget.provider,
                          selectedCategoryId: _selectedCategoryId,
                          onCategorySelected: _onChartCategorySelected,
                          onCategoryLongPress: _showSetBudgetDialog,
                          gridAnimController: _gridAnimController,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Action FABs (behind the sheet)
            ActionFabs(
              provider: widget.provider,
              onAddTransaction: (type) =>
                  _showAddTransactionModal(context, type),
            ),
            // TransactionListSheet (on top)
            TransactionListSheet(
              provider: widget.provider,
              filterCategoryId: _selectedCategoryId,
              onTransactionTap: (item) =>
                  _showEditTransactionModal(context, item),
            ),
          ],
        ),
      ),
    );
  }
}