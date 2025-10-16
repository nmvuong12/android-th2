import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database_helper.dart';
import '../models/product.dart';
import '../services/image_storage.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  final _db = DatabaseHelper.instance;
  final _imageSvc = ImageStorageService();
  final _currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

  List<String> _images = <String>[];
  String? _category;
  bool _discount = false;
  DateTime? _discountTime;

  final List<String> _categories = const <String>[
    'Điện thoại',
    'Laptop',
    'Phụ kiện',
    'Gia dụng',
    'Khác',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p != null) {
      _nameCtrl.text = p.name;
      _priceCtrl.text = p.price.toStringAsFixed(2);
      _descCtrl.text = p.description;
      _images = List<String>.from(p.imagePaths);
      _category = p.category;
      _discount = p.hasDiscount;
      _discountTime = p.discountStartAt;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final paths = await _imageSvc.pickMultipleFromGallery();
    if (paths.isEmpty) return;
    setState(() => _images.addAll(paths));
  }

  Future<void> _takePhoto() async {
    final path = await _imageSvc.takePhoto();
    if (path == null) return;
    setState(() => _images.add(path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final product = Product(
      id: widget.product?.id,
      name: _nameCtrl.text.trim(),
      price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
      description: _descCtrl.text.trim(),
      imagePaths: _images,
      category: _category ?? 'Khác',
      hasDiscount: _discount,
      discountStartAt: _discount ? _discountTime : null,
    );
    if (product.id == null) {
      await _db.insertProduct(product);
    } else {
      await _db.updateProduct(product);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _discountTime ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_discountTime ?? now),
    );
    if (time == null) return;
    setState(() {
      _discountTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Thêm sản phẩm' : 'Chỉnh sửa sản phẩm'),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.save)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên sản phẩm'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nhập tên' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Giá (${_currency.currencySymbol})'),
                validator: (v) => (double.tryParse(v ?? '') == null) ? 'Nhập giá hợp lệ' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
              const SizedBox(height: 16),
              Text('Hình ảnh', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Chọn ảnh'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _takePhoto,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Chụp ảnh'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _images
                    .map((path) => Stack(
                          alignment: Alignment.topRight,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(path),
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.close, color: Colors.white, size: 18),
                                onPressed: () => setState(() => _images.remove(path)),
                              ),
                            )
                          ],
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                items: _categories
                    .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v),
                decoration: const InputDecoration(labelText: 'Danh mục'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _discount,
                title: const Text('Ưu đãi'),
                onChanged: (v) => setState(() => _discount = v),
              ),
              if (_discount) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(_discountTime == null
                          ? 'Chưa chọn thời gian'
                          : DateFormat('dd/MM/yyyy HH:mm').format(_discountTime!)),
                    ),
                    TextButton.icon(
                      onPressed: _pickDateTime,
                      icon: const Icon(Icons.date_range),
                      label: const Text('Chọn thời gian'),
                    )
                  ],
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Hủy'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _save,
                    child: const Text('Lưu'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}


