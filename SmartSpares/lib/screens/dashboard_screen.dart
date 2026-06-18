import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_state.dart';
import '../providers/inventory_provider.dart';
import '../providers/cart_provider.dart';
import 'directory_screen.dart';
import 'admin_stats_screen.dart';
import 'auth_screen.dart';
import 'reports_screen.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const categories = ['Engine', 'Brakes', 'Suspension', 'Electrical', 'Accessories'];

  static const Map<String, String> categoryImages = {
    'Engine': 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?q=80&w=1200',
    'Brakes': 'https://images.unsplash.com/photo-1612462551868-fba9670d4462?q=80&w=1200',
    'Suspension': 'https://images.unsplash.com/photo-1565130838609-c3a86655db61?q=80&w=1200',
    'Electrical': 'https://images.unsplash.com/photo-1582719478250-8b2a4e3f9b4d?q=80&w=1200',
    'Accessories': 'https://images.unsplash.com/photo-1542362567-b07e54358753?q=80&w=1200',
  };
  @override
  Widget build(BuildContext context) {
    final app = Provider.of<AppState>(context);
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('SmartSpares Hub'),
        actions: [
          IconButton(
            tooltip: 'My orders',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrdersScreen())),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          IconButton(
            tooltip: 'Shopping cart',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
            icon: Badge(
              isLabelVisible: cart.itemCount > 0,
              label: Text('${cart.itemCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('isLoggedIn');
              await prefs.remove('userEmail');
              await prefs.remove('userRole');
              Provider.of<AppState>(context, listen: false).setRole(AppUserRole.customer);
              Provider.of<InventoryProvider>(context, listen: false).toggleRole(UserRole.customer);
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
            },
            icon: const Icon(Icons.exit_to_app),
          ),
          Row(children: [
            Text(app.currentRole == AppUserRole.mechanic ? 'Mechanic' : 'Customer'),
            const SizedBox(width: 8),
            Switch(
              value: app.currentRole == AppUserRole.mechanic,
              activeColor: const Color(0xFFF59E0B),
              onChanged: (v) => app.setRole(v ? AppUserRole.mechanic : AppUserRole.customer),
            ),
          ]),
          if (app.currentRole == AppUserRole.mechanic)
            IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminStatsScreen())), icon: const Icon(Icons.bar_chart)),
        ],
      ),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1549921296-3f8a0b1a7b3b?q=80&w=1600',
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(color: const Color(0xFF0B1020));
              },
            ),
          ),
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.45), Colors.black.withOpacity(0.6)],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Frosted search header
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.white70),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DirectoryScreen())),
                                child: Text('Search parts, SKU, or compatibility...', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                              ),
                            ),
                            IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list, color: Colors.white70)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 760;

                      if (isWide) {
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _quickActionTile(
                                    context,
                                    title: 'Open Directory',
                                    subtitle: 'Browse live parts inventory and category filters.',
                                    icon: Icons.storefront_outlined,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const DirectoryScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _quickActionTile(
                                    context,
                                    title: 'Shopping Cart',
                                    subtitle: 'Review items and place your online order.',
                                    icon: Icons.shopping_cart_outlined,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const CartScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _quickActionTile(
                                    context,
                                    title: 'My Orders',
                                    subtitle: 'Track order history and purchase details.',
                                    icon: Icons.receipt_long_outlined,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const OrdersScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _quickActionTile(
                                    context,
                                    title: 'Reports Centre',
                                    subtitle: 'Review valuation, stock distribution, and report logs.',
                                    icon: Icons.assessment_outlined,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const ReportsScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          _quickActionTile(
                            context,
                            title: 'Open Directory',
                            subtitle: 'Browse live parts inventory and category filters.',
                            icon: Icons.storefront_outlined,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const DirectoryScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _quickActionTile(
                            context,
                            title: 'Shopping Cart',
                            subtitle: 'Review items and place your online order.',
                            icon: Icons.shopping_cart_outlined,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CartScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _quickActionTile(
                            context,
                            title: 'My Orders',
                            subtitle: 'Track order history and purchase details.',
                            icon: Icons.receipt_long_outlined,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const OrdersScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _quickActionTile(
                            context,
                            title: 'Reports Centre',
                            subtitle: 'Review valuation, stock distribution, and report logs.',
                            icon: Icons.assessment_outlined,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ReportsScreen(),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('Categories', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: MediaQuery.of(context).size.width > 800 ? 5 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: categories.map((c) => _categoryTile(context, c)).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: const Color(0xFFF59E0B)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryTile(BuildContext context, String category) {
    final image = categoryImages[category] ?? '';
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DirectoryScreen(initialCategory: category))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    image,
                    fit: BoxFit.cover,
                    frameBuilder: (context, child, frame, _) {
                      final visible = frame != null;
                      return AnimatedOpacity(
                        opacity: visible ? 1 : 0,
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOut,
                        child: child,
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(color: Colors.black26),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Text(category, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, shadows: [Shadow(blurRadius: 6, color: Colors.black45)])),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
