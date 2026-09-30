import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/category_ui.dart';
import '../../core/formatters.dart';
import '../../database/database_helper.dart';
import '../../models/product.dart';
import '../../state/app_scope.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  late Future<List<Product>> _productsFuture;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _productsFuture =
        DatabaseHelper.instance.getProducts(includeInactive: true);
  }

  Future<void> _refresh() async {
    setState(_reload);
    await _productsFuture;
  }

  Future<void> _openProductForm([Product? product]) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ProductFormSheet(product: product),
    );

    if (changed == true && mounted) {
      await AppScope.of(context, listen: false).refreshProducts();
      await _refresh();
    }
  }

  Future<void> _toggleProduct(Product product) async {
    if (product.id == null) return;
    await DatabaseHelper.instance
        .setProductActive(product.id!, !product.isActive);
    if (!mounted) return;
    await AppScope.of(context, listen: false).refreshProducts();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ürün Yönetimi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openProductForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yeni Ürün'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              children: [
                _FilterChip(
                  label: 'Tümü',
                  selected: _filter == 'all',
                  onSelected: () => setState(() => _filter = 'all'),
                ),
                for (final category in CategoryUi.all)
                  _FilterChip(
                    label: '${category.emoji} ${category.title}',
                    selected: _filter == category.keyName,
                    onSelected: () =>
                        setState(() => _filter = category.keyName),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Ürünler yüklenemedi: ${snapshot.error}'));
                }

                final allProducts = snapshot.data ?? [];
                final products = _filter == 'all'
                    ? allProducts
                    : allProducts
                        .where((product) => product.category == _filter)
                        .toList();

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 7, 16, 90),
                    itemCount: products.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final category = CategoryUi.fromKey(product.category);
                      return Opacity(
                        opacity: product.isActive ? 1 : 0.52,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(13),
                            child: Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color:
                                        category.color.withValues(alpha: 0.22),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(category.emoji,
                                      style: const TextStyle(fontSize: 31)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              product.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w900),
                                            ),
                                          ),
                                          Text(
                                            formatPrice(product.price),
                                            style: TextStyle(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        product.isActive
                                            ? '${category.title} · Satışta'
                                            : '${category.title} · Pasif',
                                        style: TextStyle(
                                          color: product.isActive
                                              ? const Color(0xFF39B980)
                                              : Colors.white38,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _openProductForm(product);
                                    } else if (value == 'toggle') {
                                      _toggleProduct(product);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                        value: 'edit', child: Text('Düzenle')),
                                    PopupMenuItem(
                                      value: 'toggle',
                                      child: Text(product.isActive
                                          ? 'Pasif Yap'
                                          : 'Aktif Yap'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onSelected});

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({this.product});

  final Product? product;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late String _category;
  late bool _isActive;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController =
        TextEditingController(text: product?.description ?? '');
    _priceController = TextEditingController(
      text: product == null
          ? ''
          : product.price.toStringAsFixed(product.price % 1 == 0 ? 0 : 2),
    );
    _category = product?.category ?? 'burger';
    _isActive = product?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final price = double.parse(_priceController.text.replaceAll(',', '.'));
    final product = Product(
      id: widget.product?.id,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      price: price,
      isActive: _isActive,
    );

    setState(() => _isSaving = true);
    try {
      if (widget.product == null) {
        await DatabaseHelper.instance.insertProduct(product);
      } else {
        await DatabaseHelper.instance.updateProduct(product);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ürün kaydedilemedi: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          4,
          18,
          18 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product == null ? 'Yeni Ürün Ekle' : 'Ürünü Düzenle',
                  style: const TextStyle(
                      fontSize: 23, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Ürün Adı'),
                  validator: (value) {
                    if (value == null || value.trim().length < 3) {
                      return 'Ürün adı en az 3 karakter olmalıdır.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 11),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final category in CategoryUi.all)
                      DropdownMenuItem(
                        value: category.keyName,
                        child: Text('${category.emoji} ${category.title}'),
                      ),
                  ],
                  onChanged: (value) => setState(() => _category = value!),
                ),
                const SizedBox(height: 11),
                TextFormField(
                  controller: _priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))
                  ],
                  decoration: const InputDecoration(
                      labelText: 'Fiyat', prefixText: '₺ '),
                  validator: (value) {
                    final parsed =
                        double.tryParse((value ?? '').replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Geçerli bir fiyat giriniz.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 11),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                      labelText: 'Açıklama', alignLabelWithHint: true),
                  validator: (value) {
                    if (value == null || value.trim().length < 8) {
                      return 'Açıklama en az 8 karakter olmalıdır.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ürün satışta',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(_isActive
                      ? 'Müşteri menüsünde görünür.'
                      : 'Müşteri menüsünde gizlenir.'),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.black),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'KAYDEDİLİYOR...' : 'KAYDET'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
