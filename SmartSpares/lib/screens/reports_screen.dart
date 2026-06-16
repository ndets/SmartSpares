import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/local_storage_helper.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const List<String> _categories = <String>[
    'Engine',
    'Brakes',
    'Suspension',
    'Electrical',
    'Accessories',
  ];

  late final Future<_ReportsSnapshot> _reportsFuture;
  final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_KE',
    symbol: 'KES ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _reportsFuture = _loadReports();
  }

  Future<_ReportsSnapshot> _loadReports() async {
    final storage = LocalStorageHelper.instance;
    await storage.initDatabase();
    final records = await storage.getAllParts();
    return _ReportsSnapshot.fromRecords(records, categories: _categories);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Reports Centre'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          const _ReportsBackground(),
          SafeArea(
            child: FutureBuilder<_ReportsSnapshot>(
              future: _reportsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.amber.shade700,
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _GlassPanel(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.report_gmailerrorred_rounded,
                              color: Colors.amber,
                              size: 42,
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Reports failed to load',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snapshot.error.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final report = snapshot.data;
                if (report == null) {
                  return const Center(
                    child: Text(
                      'No report data available.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Premium Inventory Intelligence',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'A live academic reporting view generated from persisted SmartSpares Hub inventory records.',
                              style: TextStyle(
                                color: Colors.white70,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _StatusChip(
                                  icon: Icons.inventory_2_outlined,
                                  label:
                                      '${report.uniquePartsStocked} active parts tracked',
                                ),
                                _StatusChip(
                                  icon: Icons.category_outlined,
                                  label:
                                      '${report.categoryDistribution.length} category groups summarised',
                                ),
                                const _StatusChip(
                                  icon: Icons.storage_rounded,
                                  label: 'Backed by local database cache',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 880;
                          final cardWidth = isWide
                              ? (constraints.maxWidth - 24) / 3
                              : constraints.maxWidth;

                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: cardWidth,
                                child: _MetricCard(
                                  title: 'Total App Assets Valuation',
                                  value: _currency.format(report.totalValuation),
                                  icon: Icons.payments_outlined,
                                  accentColor: Colors.amber,
                                  subtitle:
                                      'Computed from unit price multiplied by stock count.',
                                ),
                              ),
                              SizedBox(
                                width: cardWidth,
                                child: _MetricCard(
                                  title: 'Unique Spare Parts Stocked',
                                  value: report.uniquePartsStocked.toString(),
                                  icon: Icons.widgets_outlined,
                                  accentColor: const Color(0xFF38BDF8),
                                  subtitle:
                                      'Counts active inventory records available in the system.',
                                ),
                              ),
                              SizedBox(
                                width: cardWidth,
                                child: _MetricCard(
                                  title: 'Total Units On Hand',
                                  value: report.totalUnits.toString(),
                                  icon: Icons.inventory_outlined,
                                  accentColor: const Color(0xFF34D399),
                                  subtitle:
                                      'Sums all current stock quantities across the store.',
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      _GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Category Distribution',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Breakdown of stocked spare parts across the five core automotive categories.',
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 16),
                            ...report.categoryDistribution.entries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _CategoryDistributionTile(
                                  category: entry.key,
                                  count: entry.value,
                                  totalCount: report.uniquePartsStocked,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Store Purchase History Log',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Structured report log generated from persisted inventory records to support academic review.',
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 16),
                            _PurchaseHistorySection(
                              entries: report.purchaseHistoryEntries,
                              currency: _currency,
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _ReportsBackground extends StatelessWidget {
  const _ReportsBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF050816),
                  Color(0xFF0B1020),
                  Color(0xFF111827),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -30,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amber.withOpacity(0.10),
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: -40,
          child: Container(
            width: 240,
            height: 240,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x2238BDF8),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassPanel extends StatelessWidget {
  final Widget child;

  const _GlassPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.09)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 24,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: accentColor),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white60,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatusChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.amber),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDistributionTile extends StatelessWidget {
  final String category;
  final int count;
  final int totalCount;

  const _CategoryDistributionTile({
    required this.category,
    required this.count,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = totalCount == 0 ? 0.0 : count / totalCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                category,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$count parts',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: ratio,
            backgroundColor: Colors.white.withOpacity(0.08),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
          ),
        ),
      ],
    );
  }
}

class _PurchaseHistorySection extends StatelessWidget {
  final List<_PurchaseHistoryEntry> entries;
  final NumberFormat currency;

  const _PurchaseHistorySection({
    required this.entries,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 920;

    if (isWide) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          dataTextStyle: const TextStyle(color: Colors.white70),
          columnSpacing: 22,
          columns: const [
            DataColumn(label: Text('Reference')),
            DataColumn(label: Text('Part')),
            DataColumn(label: Text('Category')),
            DataColumn(label: Text('Units')),
            DataColumn(label: Text('Unit Price')),
            DataColumn(label: Text('Stock Value')),
            DataColumn(label: Text('Status')),
          ],
          rows: entries
              .map(
                (entry) => DataRow(
                  cells: [
                    DataCell(Text(entry.reference)),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(entry.partName),
                          Text(
                            entry.partNumber,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text(entry.category)),
                    DataCell(Text(entry.quantity.toString())),
                    DataCell(Text(currency.format(entry.unitPrice))),
                    DataCell(Text(currency.format(entry.stockValue))),
                    DataCell(Text(entry.statusLabel)),
                  ],
                ),
              )
              .toList(growable: false),
        ),
      );
    }

    return ListView.separated(
      itemCount: entries.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      entry.reference,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    entry.statusLabel,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                entry.partName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${entry.partNumber} • ${entry.category}',
                style: const TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _LogValue(
                      label: 'Units',
                      value: entry.quantity.toString(),
                    ),
                  ),
                  Expanded(
                    child: _LogValue(
                      label: 'Unit Price',
                      value: currency.format(entry.unitPrice),
                    ),
                  ),
                  Expanded(
                    child: _LogValue(
                      label: 'Stock Value',
                      value: currency.format(entry.stockValue),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LogValue extends StatelessWidget {
  final String label;
  final String value;

  const _LogValue({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ReportsSnapshot {
  final double totalValuation;
  final int uniquePartsStocked;
  final int totalUnits;
  final Map<String, int> categoryDistribution;
  final List<_PurchaseHistoryEntry> purchaseHistoryEntries;

  const _ReportsSnapshot({
    required this.totalValuation,
    required this.uniquePartsStocked,
    required this.totalUnits,
    required this.categoryDistribution,
    required this.purchaseHistoryEntries,
  });

  factory _ReportsSnapshot.fromRecords(
    List<Map<String, dynamic>> records, {
    required List<String> categories,
  }) {
    final categoryDistribution = <String, int>{
      for (final category in categories) category: 0,
    };

    var totalValuation = 0.0;
    var totalUnits = 0;
    var uniquePartsStocked = 0;
    final purchaseHistoryEntries = <_PurchaseHistoryEntry>[];

    for (var index = 0; index < records.length; index++) {
      final item = records[index];
      final category = _readString(item['category'], fallback: 'Accessories');
      final quantity = _readInt(item['stockCount']);
      final unitPrice = _readDouble(item['priceRetail'] ?? item['price']);
      final stockValue = unitPrice * quantity;
      final isActive = _readString(item['id']).isNotEmpty &&
          _readString(item['name']).isNotEmpty;

      if (categoryDistribution.containsKey(category)) {
        categoryDistribution[category] = categoryDistribution[category]! + 1;
      } else {
        categoryDistribution[category] =
            (categoryDistribution[category] ?? 0) + 1;
      }

      totalValuation += stockValue;
      totalUnits += quantity;

      if (isActive) {
        uniquePartsStocked += 1;
      }

      purchaseHistoryEntries.add(
        _PurchaseHistoryEntry(
          reference:
              'PO-${DateTime.now().year}-${(index + 1).toString().padLeft(3, '0')}',
          partName: _readString(item['name'], fallback: 'Unnamed Part'),
          partNumber: _readString(
            item['partNumber'],
            fallback: 'No SKU Assigned',
          ),
          category: category,
          quantity: quantity,
          unitPrice: unitPrice,
          stockValue: stockValue,
          statusLabel: _statusLabelForQuantity(quantity),
        ),
      );
    }

    purchaseHistoryEntries.sort(
      (a, b) => b.stockValue.compareTo(a.stockValue),
    );

    return _ReportsSnapshot(
      totalValuation: totalValuation,
      uniquePartsStocked: uniquePartsStocked,
      totalUnits: totalUnits,
      categoryDistribution: categoryDistribution,
      purchaseHistoryEntries: purchaseHistoryEntries,
    );
  }

  static String _statusLabelForQuantity(int quantity) {
    if (quantity <= 0) {
      return 'Reorder Now';
    }
    if (quantity < 5) {
      return 'Low Stock';
    }
    return 'Stable Stock';
  }

  static double _readDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _readInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _readString(dynamic value, {String fallback = ''}) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }
}

class _PurchaseHistoryEntry {
  final String reference;
  final String partName;
  final String partNumber;
  final String category;
  final int quantity;
  final double unitPrice;
  final double stockValue;
  final String statusLabel;

  const _PurchaseHistoryEntry({
    required this.reference,
    required this.partName,
    required this.partNumber,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.stockValue,
    required this.statusLabel,
  });
}
