import 'package:flutter/material.dart';
import '../core/utils/currency_formatter.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';

class ManageCategoriesScreen extends StatefulWidget {
  final WalletProvider provider;

  const ManageCategoriesScreen({super.key, required this.provider});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    widget.provider.addListener(_onProviderUpdate);
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderUpdate);
    _tabController.dispose();
    super.dispose();
  }

  void _onProviderUpdate() {
    setState(() {});
  }

  void _showCategoryDialog({Category? category, required TransactionType type}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CategoryFormDialog(
        provider: widget.provider,
        initialType: type,
        existingCategory: category,
      ),
    );
  }

  void _confirmDelete(Category category) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Kategori?', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
        content: Text("Yakin mau hapus '${category.name}'?", style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('BATAL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7675),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              // Capture references before async operation
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(ctx);
              
              final bool success = await widget.provider.deleteCategory(category.id);
              navigator.pop();
              if (!success) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Masih dipakai di transaksi atau transaksi berulang, jadi nggak bisa dihapus.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('HAPUS', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Kelola Kategori', style: TextStyle(color: textColor, fontWeight: FontWeight.w800)),
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
        bottom: TabBar(
          controller: _tabController,
          labelColor: textColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF6C5CE7),
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryList(TransactionType.expense),
          _buildCategoryList(TransactionType.income),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: isDark ? Colors.white : const Color(0xFF2D3436),
        icon: Icon(Icons.add, color: isDark ? Colors.black : Colors.white),
        label: Text('Kategori Baru', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          final type = _tabController.index == 0 ? TransactionType.expense : TransactionType.income;
          _showCategoryDialog(type: type);
        },
      ),
    );
  }

  Widget _buildCategoryList(TransactionType type) {
    final categories = widget.provider.categories.where((c) => c.type == type).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.category_outlined, size: 60, color: Colors.grey[isDark ? 700 : 300]),
            const SizedBox(height: 10),
            Text('Belum ada kategori', style: TextStyle(color: Colors.grey[isDark ? 600 : 400])),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: categories.length,
      padding: const EdgeInsets.all(20),
      itemBuilder: (context, index) {
        final cat = categories[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cat.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(cat.icon, color: cat.color),
            ),
            title: Text(cat.name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: cat.budget > 0 
              ? Text('Anggaran: ${CurrencyFormatter.format(cat.budget)}', style: const TextStyle(fontSize: 12, color: Colors.green))
              : const Text('Tanpa batas anggaran', style: TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: Colors.grey),
                  onPressed: () => _showCategoryDialog(category: cat, type: type),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Color(0xFFFF7675)),
                  onPressed: () => _confirmDelete(cat),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CategoryFormDialog extends StatefulWidget {
  final WalletProvider provider;
  final TransactionType initialType;
  final Category? existingCategory;

  const CategoryFormDialog({
    super.key, 
    required this.provider, 
    required this.initialType,
    this.existingCategory,
  });

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  late TextEditingController _nameController;
  late TextEditingController _budgetController;
  late IconData _selectedIcon;
  late Color _selectedColor;

  final List<IconData> _availableIcons = [
    Icons.restaurant, Icons.directions_car, Icons.shopping_cart, Icons.home,
    Icons.movie, Icons.flight, Icons.medical_services, Icons.school,
    Icons.pets, Icons.sports_esports, Icons.fitness_center, Icons.local_cafe,
    Icons.fastfood, Icons.work, Icons.savings, Icons.card_giftcard,
    Icons.child_friendly, Icons.build, Icons.local_mall, Icons.park,
    Icons.lightbulb, Icons.wifi, Icons.phone_android, Icons.local_gas_station
  ];

  final List<Color> _availableColors = [
    const Color(0xFFFF7675), const Color(0xFF74B9FF), const Color(0xFF55EFC4),
    const Color(0xFFA29BFE), const Color(0xFFFD79A8), const Color(0xFFFFEAA7),
    const Color(0xFF636E72), const Color(0xFFE17055), const Color(0xFF00B894),
    const Color(0xFF0984E3), const Color(0xFF6C5CE7), const Color(0xFFD63031),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingCategory?.name ?? '');
    String budgetStr = '';
    if (widget.existingCategory != null && widget.existingCategory!.budget > 0) {
      budgetStr = widget.existingCategory!.budget.toInt().toString();
    }
    _budgetController = TextEditingController(text: budgetStr);
    _selectedIcon = widget.existingCategory?.icon ?? _availableIcons[0];
    _selectedColor = widget.existingCategory?.color ?? _availableColors[0];
  }

  void _save() async {
    if (_nameController.text.isEmpty) return;
    final budgetVal = double.tryParse(_budgetController.text) ?? 0;
    if (widget.existingCategory == null) {
      final newCat = Category.create(
        id: DateTime.now().toString(),
        name: _nameController.text,
        icon: _selectedIcon,
        color: _selectedColor,
        type: widget.initialType,
        budget: budgetVal,
      );
      await widget.provider.addCategory(newCat);
    } else {
      final updatedCat = widget.existingCategory!.copyWith(
        name: _nameController.text,
        icon: _selectedIcon,
        color: _selectedColor,
        budget: budgetVal,
      );
      await widget.provider.updateCategory(updatedCat);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final inputColor = isDark ? Colors.white10 : Colors.grey[50];

    return Dialog(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: EdgeInsets.only(bottom: bottomInset),
        constraints: const BoxConstraints(maxHeight: 550),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.existingCategory == null ? 'Kategori Baru' : 'Ubah Kategori',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.grey),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    _buildLabel('Nama Kategori', textColor),
                    TextField(
                      controller: _nameController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Jajan Sore',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        filled: true,
                        fillColor: inputColor,
                        prefixIcon: const Icon(Icons.label_outline, color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (widget.initialType == TransactionType.expense) ...[
                      _buildLabel('Batas Anggaran (Opsional)', textColor),
                      TextField(
                        controller: _budgetController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          hintText: '${CurrencyFormatter.symbol} 0 (Tanpa batas)',
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          filled: true,
                          fillColor: inputColor,
                          prefixIcon: const Icon(Icons.savings_outlined, color: Colors.grey),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    _buildLabel('Pilih Warna', textColor),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _availableColors.map((color) {
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColor = color),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: _selectedColor == color 
                                ? Border.all(color: textColor, width: 3) 
                                : null,
                            ),
                            child: _selectedColor == color 
                              ? const Icon(Icons.check, color: Colors.white, size: 20) 
                              : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('Pilih Ikon', textColor),
                    Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: inputColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.grey[200]!),
                      ),
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _availableIcons.length,
                        itemBuilder: (context, index) {
                          final icon = _availableIcons[index];
                          final isSelected = _selectedIcon == icon;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedIcon = icon),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected ? _selectedColor : cardColor,
                                borderRadius: BorderRadius.circular(10),
                                border: isSelected ? null : Border.all(color: isDark ? Colors.white10 : Colors.grey[300]!),
                              ),
                              child: Icon(icon, color: isSelected ? Colors.white : Colors.grey[600], size: 18),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Fixed bottom button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : const Color(0xFF2D3436),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: Text('SIMPAN KATEGORI', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: TextStyle(fontWeight: FontWeight.bold, color: color.withValues(alpha: 0.7), fontSize: 12)),
    );
  }
}