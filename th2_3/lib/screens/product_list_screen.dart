import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database_helper.dart';
import '../models/product.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _db = DatabaseHelper.instance;
  final _currency = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _future = _db.getAllProducts();
  }

  Future<void> _reload() async {
    setState(() {
      _future = _db.getAllProducts();
    });
  }

  void _openForm({Product? product}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: FutureBuilder<List<Product>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? <Product>[];
          if (items.isEmpty) {
            return const Center(child: Text('No products'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (context, index) {
              final p = items[index];
              final thumb = p.imagePaths.isNotEmpty ? File(p.imagePaths.first) : null;
              return ListTile(
                onTap: () => _openForm(product: p),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: thumb == null
                      ? Container(
                          width: 56,
                          height: 56,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.image_not_supported),
                        )
                      : Image.file(thumb, width: 56, height: 56, fit: BoxFit.cover),
                ),
                title: Text(p.name),
                subtitle: Text('${_currency.format(p.price)} • ${p.category}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (p.id != null) {
                      await _db.deleteProduct(p.id!);
                      _reload();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}


