import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../providers/wallet_provider.dart';
import '../../core/utils/currency_formatter.dart';

class RecurringTransactionDialog extends StatefulWidget {
  final WalletProvider provider;
  final RecurringTransaction? existing; // null for new, non-null for edit

  const RecurringTransactionDialog({
    super.key,
    required this.provider,
    this.existing,
  });

  @override
  State<RecurringTransactionDialog> createState() => _RecurringTransactionDialogState();
}

class _RecurringTransactionDialogState extends State<RecurringTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late String _selectedCategoryId;
  late String _selectedAccountId;
  late RecurringFrequency _selectedFrequency;
  late DateTime _startDate;
  DateTime? _endDate;
  bool _isActive = true;

  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    
    if (isEditing) {
      final e = widget.existing!;
      _nameController.text = e.name;
      _amountController.text = CurrencyFormatter.plain(e.amount);
      _noteController.text = e.note ?? '';
      _selectedCategoryId = e.categoryId;
      _selectedAccountId = e.accountId;
      _selectedFrequency = e.frequency;
      _startDate = e.startDate;
      _endDate = e.endDate;
      _isActive = e.isActive;
    } else {
      _selectedCategoryId = widget.provider.categories.first.id;
      _selectedAccountId = widget.provider.accounts.first.id;
      _selectedFrequency = RecurringFrequency.monthly;
      _startDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStartDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : (_endDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0 || !amount.isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal harus lebih dari 0')),
      );
      return;
    }

    final now = DateTime.now();
    final recurring = RecurringTransaction(
      id: isEditing ? widget.existing!.id : 'rec_${now.millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      amount: amount,
      categoryId: _selectedCategoryId,
      accountId: _selectedAccountId,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      frequency: _selectedFrequency,
      startDate: _startDate,
      endDate: _endDate,
      // Belum pernah dibuat: tetap sehari sebelum mulai, supaya kejadian pertama tidak terlewat.
      lastGenerated: isEditing &&
              !widget.existing!.lastGenerated.isBefore(DateUtils.dateOnly(widget.existing!.startDate))
          ? widget.existing!.lastGenerated
          : DateUtils.addDaysToDate(_startDate, -1),
      isActive: _isActive,
    );

    if (isEditing) {
      widget.provider.updateRecurring(recurring);
    } else {
      widget.provider.addRecurring(recurring);
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 400,
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C5CE7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.repeat, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isEditing ? 'Ubah Transaksi Berulang' : 'Transaksi Berulang Baru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),

            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name field
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nama',
                          hintText: 'Contoh: Gaji bulanan, Netflix',
                          prefixIcon: const Icon(Icons.label_outline),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: isDark ? Colors.white10 : Colors.grey[100],
                        ),
                        validator: (v) => v?.trim().isEmpty == true ? 'Nama wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      // Amount field
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Nominal',
                          prefixIcon: const Icon(Icons.attach_money),
                          prefixText: '${widget.provider.currencySymbol} ',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: isDark ? Colors.white10 : Colors.grey[100],
                        ),
                        validator: (v) => v?.isEmpty == true ? 'Nominal wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      // Category dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategoryId,
                        decoration: InputDecoration(
                          labelText: 'Kategori',
                          prefixIcon: const Icon(Icons.category_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: isDark ? Colors.white10 : Colors.grey[100],
                        ),
                        items: widget.provider.categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat.id,
                            child: Row(
                              children: [
                                Icon(cat.icon, color: cat.color, size: 20),
                                const SizedBox(width: 8),
                                Text(cat.name),
                                const SizedBox(width: 8),
                                Text(
                                  cat.type == TransactionType.income ? '(Pemasukan)' : '(Pengeluaran)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedCategoryId = v!),
                      ),
                      const SizedBox(height: 16),

                      // Account dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _selectedAccountId,
                        decoration: InputDecoration(
                          labelText: 'Akun',
                          prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: isDark ? Colors.white10 : Colors.grey[100],
                        ),
                        items: widget.provider.accounts.map((acc) {
                          return DropdownMenuItem(
                            value: acc.id,
                            child: Row(
                              children: [
                                Icon(acc.icon, size: 20),
                                const SizedBox(width: 8),
                                Text(acc.name),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedAccountId = v!),
                      ),
                      const SizedBox(height: 20),

                      // Frequency selection
                      Text(
                        'Frekuensi',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: RecurringFrequency.values.map((freq) {
                          final isSelected = _selectedFrequency == freq;
                          final label = _getFrequencyLabel(freq);
                          return ChoiceChip(
                            label: Text(label),
                            selected: isSelected,
                            selectedColor: const Color(0xFF6C5CE7),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                            ),
                            onSelected: (_) => setState(() => _selectedFrequency = freq),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Date row
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateButton(
                              label: 'Mulai',
                              date: _startDate,
                              onTap: () => _selectDate(true),
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDateButton(
                              label: 'Berakhir',
                              date: _endDate,
                              onTap: () => _selectDate(false),
                              isDark: isDark,
                              isOptional: true,
                            ),
                          ),
                        ],
                      ),
                      if (_endDate != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => setState(() => _endDate = null),
                            child: const Text('Hapus tanggal berakhir'),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Note field
                      TextFormField(
                        controller: _noteController,
                        decoration: InputDecoration(
                          labelText: 'Catatan (Opsional)',
                          prefixIcon: const Icon(Icons.notes),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: isDark ? Colors.white10 : Colors.grey[100],
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),

                      // Active toggle
                      SwitchListTile(
                        title: const Text('Aktif'),
                        subtitle: Text(
                          _isActive ? 'Transaksi dibuat otomatis' : 'Dijeda sementara',
                          style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                        ),
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        activeThumbColor: const Color(0xFF6C5CE7),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Save button
            Container(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C5CE7),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    isEditing ? 'SIMPAN PERUBAHAN' : 'BUAT TRANSAKSI BERULANG',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required bool isDark,
    bool isOptional = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date != null
                  ? '${date.day}/${date.month}/${date.year}'
                  : (isOptional ? 'Selamanya' : 'Pilih tanggal'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: date != null ? null : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getFrequencyLabel(RecurringFrequency freq) {
    switch (freq) {
      case RecurringFrequency.daily:
        return 'Harian';
      case RecurringFrequency.weekly:
        return 'Mingguan';
      case RecurringFrequency.monthly:
        return 'Bulanan';
      case RecurringFrequency.yearly:
        return 'Tahunan';
    }
  }
}
