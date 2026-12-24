import 'package:flutter/material.dart';
import '../../core/utils/currency_formatter.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../models/models.dart';
import '../../providers/wallet_provider.dart';

/// Modal for adding or editing transactions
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
      _inputAmount = CurrencyFormatter.plain(widget.editItem!.amount);
      _selectedCategoryId = widget.editItem!.categoryId;
      _selectedAccountId = widget.editItem!.accountId;
      _selectedDate = widget.editItem!.date;
      _noteController.text = widget.editItem!.note ?? '';
    } else {
      if (widget.provider.selectedAccountId != 'all') {
        _selectedAccountId = widget.provider.selectedAccountId;
      }
    }
    // Dompet bawaan bisa sudah dihapus: jangan simpan transaksi ke dompet yang tidak ada.
    final accounts = widget.provider.accounts;
    if (!accounts.any((a) => a.id == _selectedAccountId)) {
      _selectedAccountId = accounts.first.id;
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
      if (value == '.') {
        if (!_inputAmount.contains('.') && _inputAmount.length < 11) _inputAmount += value;
      } else if (value == '000') {
        if (_inputAmount != '0' && !_inputAmount.contains('.') && _inputAmount.length < 10) _inputAmount += value;
      } else if (_inputAmount == '0') {
        _inputAmount = value;
      } else if (_inputAmount.length < 12) {
        _inputAmount += value;
      }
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
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: widget.provider.isDark
              ? ThemeData.dark()
              : ThemeData.light().copyWith(
                  colorScheme: ColorScheme.light(
                    primary: widget.type == TransactionType.expense
                        ? AppColors.expense
                        : AppColors.income,
                  ),
                ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          now.hour,
          now.minute,
        );
      });
    }
  }

  double get _amount => double.tryParse(_inputAmount) ?? 0;

  bool get _canSave => _selectedCategoryId != null && _amount > 0;

  void _submit() {
    if (_selectedCategoryId == null || _amount <= 0) return;
    final newTx = TransactionItem(
      id: widget.editItem?.id ?? DateTime.now().toString(),
      amount: _amount,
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
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return 'Hari ini';
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.provider.isDark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final secondaryBg = isDark ? Colors.white10 : Colors.grey[100];

    final color = widget.type == TransactionType.expense
        ? AppColors.expense
        : AppColors.income;
    final availableCategories = widget.provider.categories
        .where((c) => c.type == widget.type)
        .toList();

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
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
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
                  Text(
                    widget.editItem != null
                        ? 'Ubah'
                        : (widget.type == TransactionType.expense
                            ? 'Pengeluaran'
                            : 'Pemasukan'),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    child: Text(
                      '${CurrencyFormatter.symbol} $_inputAmount',
                      style: TextStyle(
                        color: color,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: secondaryBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white12
                                    : Colors.grey[300]!,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: isDark
                                      ? Colors.grey[300]
                                      : Colors.grey[700],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _formatDateDisplay(_selectedDate),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: secondaryBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedAccountId,
                              dropdownColor: cardColor,
                              isDense: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                size: 16,
                              ),
                              items: widget.provider.accounts.map((acc) {
                                return DropdownMenuItem(
                                  value: acc.id,
                                  child: Text(
                                    acc.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedAccountId = val!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                      border: isSelected
                          ? null
                          : Border.all(
                              color: isDark
                                  ? Colors.white12
                                  : Colors.grey[200]!,
                            ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          cat.icon,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.grey[400] : cat.color),
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600]),
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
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
                hintText: 'Tambah catatan...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.edit_note, color: Colors.grey[400]),
                filled: true,
                fillColor: secondaryBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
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
                  Expanded(
                    child: Row(
                      children: [
                        _key('1', textColor),
                        _key('2', textColor),
                        _key('3', textColor),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        _key('4', textColor),
                        _key('5', textColor),
                        _key('6', textColor),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        _key('7', textColor),
                        _key('8', textColor),
                        _key('9', textColor),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        // Rupiah tidak pakai sen: titik gampang dikira pemisah ribuan.
                        CurrencyFormatter.code == 'IDR'
                            ? _key('000', textColor)
                            : _key('.', textColor, icon: Icons.circle, iconSize: 8),
                        _key('0', textColor),
                        _actionKey(
                          Icons.backspace_outlined,
                          _onBackspace,
                          textColor,
                        ),
                      ],
                    ),
                  ),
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
                  backgroundColor: color,
                  disabledBackgroundColor: isDark ? Colors.white10 : Colors.grey[300],
                  elevation: _canSave ? 8 : 0,
                  shadowColor: color.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: _canSave ? _submit : null,
                child: Text(
                  _selectedCategoryId == null
                      ? 'Pilih kategori dulu'
                      : (_amount <= 0 ? 'Isi nominal dulu' : 'SIMPAN TRANSAKSI'),
                  style: TextStyle(
                    color: _canSave ? Colors.white : (isDark ? Colors.white60 : Colors.grey[700]),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _key(String label, Color textColor,
      {IconData? icon, double iconSize = 24}) {
    return Expanded(
      child: InkWell(
        onTap: () => _onKeypadTap(label),
        borderRadius: BorderRadius.circular(30),
        child: Center(
          child: icon != null
              ? Icon(icon, size: iconSize, color: textColor)
              : Text(
                  label,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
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
          child: Icon(
            icon,
            size: 24,
            color: textColor.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}
