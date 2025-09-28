import 'package:flutter/material.dart';
import '../common/models.dart';
import '../products/products_repository.dart';
import '../suppliers/suppliers_repository.dart';
import '../transactions/transactions_repository.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _noteController = TextEditingController();
  
  final _productsRepo = ProductsRepository();
  final _suppliersRepo = SuppliersRepository();
  final _transactionsRepo = TransactionsRepository();
  
  List<ProductDto> _products = [];
  List<SupplierDto> _suppliers = [];
  ProductDto? _selectedProduct;
  SupplierDto? _selectedSupplier;
  
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _descriptionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final products = await _productsRepo.getAll();
      final suppliers = await _suppliersRepo.getAll();
      
      setState(() {
        _products = products;
        _suppliers = suppliers;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _submitPurchase() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await _transactionsRepo.purchase(
        productId: _selectedProduct!.id,
        quantity: int.parse(_quantityController.text),
        supplierId: _selectedSupplier?.id,
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Purchase completed successfully!')),
        );
        _resetForm();
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _resetForm() {
    _quantityController.clear();
    _descriptionController.clear();
    _noteController.clear();
    setState(() {
      _selectedProduct = null;
      _selectedSupplier = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Purchase Products')),
      body: _isLoading && _products.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_error != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        
                        // Product Selection
                        DropdownButtonFormField<ProductDto>(
                          value: _selectedProduct,
                          decoration: const InputDecoration(
                            labelText: 'Select Product',
                            border: OutlineInputBorder(),
                          ),
                          items: _products.map((product) {
                            return DropdownMenuItem<ProductDto>(
                              value: product,
                              child: Text('${product.name} (${product.sku})'),
                            );
                          }).toList(),
                          onChanged: (product) {
                            setState(() {
                              _selectedProduct = product;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a product';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Supplier Selection (Optional)
                        DropdownButtonFormField<SupplierDto>(
                          value: _selectedSupplier,
                          decoration: const InputDecoration(
                            labelText: 'Select Supplier (Optional)',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            const DropdownMenuItem<SupplierDto>(
                              value: null,
                              child: Text('No supplier'),
                            ),
                            ..._suppliers.map((supplier) {
                              return DropdownMenuItem<SupplierDto>(
                                value: supplier,
                                child: Text(supplier.name),
                              );
                            }),
                          ],
                          onChanged: (supplier) {
                            setState(() {
                              _selectedSupplier = supplier;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Quantity
                        TextFormField(
                          controller: _quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Quantity',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Quantity is required';
                            }
                            if (int.tryParse(value) == null || int.parse(value) <= 0) {
                              return 'Enter a valid quantity';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description (Optional)',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        
                        // Note
                        TextFormField(
                          controller: _noteController,
                          decoration: const InputDecoration(
                            labelText: 'Note (Optional)',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 24),
                        
                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submitPurchase,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Complete Purchase'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
