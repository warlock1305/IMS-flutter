import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/products/products_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/suppliers/suppliers_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../features/auth/auth_provider.dart';
import '../features/auth/login_screen.dart';
import '../features/purchase/purchase_screen.dart';
import '../features/sell/sell_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/profile/profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  
  List<Widget> get _pages {
    final auth = context.read<AuthProvider>();
    final pages = <Widget>[];
    
    // Dashboard - available to all authenticated users
    pages.add(const DashboardScreen());
    
    // Admin-only pages
    if (auth.isAdmin) {
      pages.addAll([
        const ProductsScreen(),
        const CategoriesScreen(),
        const SuppliersScreen(),
      ]);
    }
    
    // Available to all authenticated users
    pages.addAll([
      const TransactionsScreen(),
      const PurchaseScreen(),
      const SellScreen(),
      const ProfileScreen(),
    ]);
    
    return pages;
  }
  
  List<Map<String, dynamic>> get _menuItems {
    final auth = context.read<AuthProvider>();
    final items = <Map<String, dynamic>>[];
    
    // Dashboard - available to all authenticated users
    items.add({
      'title': 'Dashboard',
      'icon': Icons.dashboard_outlined,
      'selectedIcon': Icons.dashboard,
      'index': 0,
    });
    
    // Admin-only items
    if (auth.isAdmin) {
      items.addAll([
        {
          'title': 'Products',
          'icon': Icons.inventory_2_outlined,
          'selectedIcon': Icons.inventory_2,
          'index': 1,
        },
        {
          'title': 'Categories',
          'icon': Icons.category_outlined,
          'selectedIcon': Icons.category,
          'index': 2,
        },
        {
          'title': 'Suppliers',
          'icon': Icons.store_outlined,
          'selectedIcon': Icons.store,
          'index': 3,
        },
      ]);
    }
    
    // Available to all authenticated users
    final baseIndex = auth.isAdmin ? 4 : 1;
    items.addAll([
      {
        'title': 'Transactions',
        'icon': Icons.swap_horiz_outlined,
        'selectedIcon': Icons.swap_horiz,
        'index': baseIndex,
      },
      {
        'title': 'Purchase',
        'icon': Icons.shopping_cart_outlined,
        'selectedIcon': Icons.shopping_cart,
        'index': baseIndex + 1,
      },
      {
        'title': 'Sell',
        'icon': Icons.sell_outlined,
        'selectedIcon': Icons.sell,
        'index': baseIndex + 2,
      },
      {
        'title': 'Profile',
        'icon': Icons.person_outlined,
        'selectedIcon': Icons.person,
        'index': baseIndex + 3,
      },
    ]);
    
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
        actions: [
          IconButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const AuthGate()),
                );
              }
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.indigo,
              ),
              child: Center(
                child: Text(
                  'IMS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isSelected = _selectedIndex == item['index'];
                  
                  return ListTile(
                    leading: Icon(
                      isSelected ? item['selectedIcon'] : item['icon'],
                      color: isSelected ? Colors.indigo : null,
                    ),
                    title: Text(
                      item['title'],
                      style: TextStyle(
                        color: isSelected ? Colors.indigo : null,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                    selected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedIndex = item['index'];
                      });
                      Navigator.pop(context); // Close drawer
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
    );
  }
}


