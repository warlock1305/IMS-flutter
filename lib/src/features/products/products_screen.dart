import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';
import '../common/models.dart';
import 'edit_product_screen.dart';
import 'products_repository.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _repo = ProductsRepository();
  List<ProductDto> _products = [];
  bool _loading = false;
  bool _loadingMore = false;
  String _message = '';
  int _itemsPerPage = 10;
  int _currentOffset = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadInitialProducts();
  }

  void _showMessage(String msg) {
    setState(() {
      _message = msg;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> _loadInitialProducts() async {
    setState(() {
      _loading = true;
      _products = [];
      _currentOffset = 0;
      _hasMore = true;
    });
    try {
      final all = await _repo.getAll();
      setState(() {
        _products = all.take(_itemsPerPage).toList();
        _currentOffset = _products.length;
        _hasMore = all.length > _products.length;
      });
    } catch (e) {
      _showMessage('Error loading products: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadMoreProducts() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final all = await _repo.getAll();
      final next = all.skip(_currentOffset).take(_itemsPerPage).toList();
      setState(() {
        _products.addAll(next);
        _currentOffset = _products.length;
        _hasMore = all.length > _products.length;
      });
    } catch (e) {
      _showMessage('Error loading more products: $e');
    } finally {
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _deleteProduct(ProductDto product) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Delete "${product.name}"?',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      try {
        await _repo.delete(product.id);
        _showMessage('Product deleted');
        _loadInitialProducts();
      } catch (e) {
        _showMessage('Error deleting product: $e');
      }
    }
  }

  Future<void> _editProduct(ProductDto product) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProductScreen(product: product),
      ),
    );
    if (result == true) {
      _loadInitialProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          if (auth.isAdmin)
            IconButton(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const EditProductScreen(),
                  ),
                );
                if (result == true) {
                  _loadInitialProducts();
                }
              },
              icon: const Icon(Icons.add),
              tooltip: 'Add Product',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadInitialProducts,
              child: ListView.builder(
                itemCount: _products.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i < _products.length) {
                    final p = _products[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: p.imageUrl != null && p.imageUrl!.isNotEmpty
                            ? CircleAvatar(
                                backgroundImage:
                                    NetworkImage(_imageUrl(p.imageUrl!)))
                            : const CircleAvatar(
                                child: Icon(Icons.inventory_2)),
                        title: Text(p.name),
                        subtitle: Text(p.sku),
                        onTap: () => auth.isAdmin ? _editProduct(p) : null,
                        trailing: auth.isAdmin
                            ? IconButton(
                                icon: const Icon(Icons.more_vert),
                                onPressed: () async {
                                  showModalBottomSheet(
                                    context: context,
                                    builder: (context) => Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ListTile(
                                          leading: const Icon(Icons.edit),
                                          title: const Text('Edit'),
                                          onTap: () {
                                            Navigator.pop(context);
                                            _editProduct(p);
                                          },
                                        ),
                                        ListTile(
                                          leading: const Icon(Icons.delete,
                                              color: Colors.red),
                                          title: const Text('Delete',
                                              style:
                                                  TextStyle(color: Colors.red)),
                                          onTap: () {
                                            Navigator.pop(context);
                                            _deleteProduct(p);
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              )
                            : null,
                      ),
                    );
                  } else {
                    // Load More button
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: _loadingMore
                            ? const CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: _loadMoreProducts,
                                child: const Text('Load More'),
                              ),
                      ),
                    );
                  }
                },
              ),
            ),
    );
  }

  String _imageUrl(String path) {
    if (path.startsWith('http')) return path;
    return 'http://' +
        (Theme.of(context).platform == TargetPlatform.android
            ? '10.0.2.2'
            : 'localhost') +
        ':5050/' +
        path;
  }
}
