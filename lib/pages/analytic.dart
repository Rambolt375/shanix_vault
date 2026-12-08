import 'package:flutter/material.dart';
import 'package:shanix_vault/services/database_service.dart';

class Analytic extends StatefulWidget {
  const Analytic({super.key});

  @override
  State<Analytic> createState() => _AnalyticState();
}

class _AnalyticState extends State<Analytic> {
  final DatabaseService _databaseService = DatabaseService.instance;

  bool _isLoading = true;
  int _burnRate = 0;
  double _avgMonthly = 0.0;
  List _topCategories = [];
  List _monthlyHistory = [];

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);

    final results = await Future.wait([
      _databaseService.burnRateMonthly(),
      _databaseService.avgMonthlySpend(),
      _databaseService.topSpendCategory(),
      _databaseService.monthlySpending(),
    ]);

    final burnRaw = results[0];
    final avgRaw = results[1];

    setState(() {
      _burnRate = burnRaw is int
          ? burnRaw
          : ((burnRaw as List).first['this_month_spend'] as num?)?.toInt() ?? 0;

      _avgMonthly = avgRaw is double
          ? avgRaw
          : ((avgRaw as List).first['avg_monthly_spend'] as num?)?.toDouble() ??
                0.0;

      _topCategories = List.from(results[2] as List);
      _monthlyHistory = List.from(results[3] as List);
      _isLoading = false;
    });
  }

  String _formatRp(num value) {
    final intVal = value.round();
    final str = intVal.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '${intVal < 0 ? '-' : ''}Rp ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final secondary = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primary,
        title: Text('Spending Analytic', style: TextStyle(color: secondary)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: secondary),
            onPressed: _loadAnalytics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAnalytics,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          title: 'THIS MONTH',
                          amount: _formatRp(_burnRate),
                          subtitle: _avgMonthly > 0
                              ? (_burnRate > _avgMonthly
                                    ? 'Above avg'
                                    : 'Within avg')
                              : 'Current burn',
                          accentColor:
                              _burnRate > _avgMonthly && _avgMonthly > 0
                              ? Colors.redAccent
                              : Colors.green,
                          icon: Icons.local_fire_department_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildKpiCard(
                          title: 'MONTHLY AVG',
                          amount: _formatRp(_avgMonthly),
                          subtitle: '${_monthlyHistory.length} mo tracked',
                          accentColor: secondary,
                          icon: Icons.analytics_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTopCategoriesCard(primary),
                  const SizedBox(height: 16),
                  _buildMonthlyHistoryCard(primary),
                ],
              ),
            ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String amount,
    required String subtitle,
    required Color accentColor,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.6,
                  ),
                ),
                Icon(icon, size: 18, color: accentColor),
              ],
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCategoriesCard(Color accentColor) {
    final totalAllCategories = _topCategories.fold<int>(
      0,
      (sum, row) => sum + ((row['total_spent'] as num?)?.toInt() ?? 0),
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Spending Categories',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            if (_topCategories.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No expense records yet.'),
              )
            else
              ..._topCategories.map((row) {
                final category =
                    (row['category'] as String?) ?? 'Uncategorized';
                final spent = (row['total_spent'] as num?)?.toInt() ?? 0;
                final count = (row['tx_count'] as num?)?.toInt() ?? 0;
                final ratio = totalAllCategories > 0
                    ? (spent / totalAllCategories).clamp(0.0, 1.0)
                    : 0.0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$category ($count tx)',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${_formatRp(spent)} (${(ratio * 100).toStringAsFixed(0)}%)',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyHistoryCard(Color accentColor) {
    final maxMonthSpend = _monthlyHistory.fold<int>(0, (maxVal, row) {
      final val = (row['monthly_total'] as num?)?.toInt() ?? 0;
      return val > maxVal ? val : maxVal;
    });

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Spending',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            if (_monthlyHistory.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No monthly history yet.'),
              )
            else
              ..._monthlyHistory.map((row) {
                final month = (row['month'] as String?) ?? '-';
                final total = (row['monthly_total'] as num?)?.toInt() ?? 0;
                final ratio = maxMonthSpend > 0
                    ? (total / maxMonthSpend).clamp(0.0, 1.0)
                    : 0.0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            month,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _formatRp(total),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            accentColor.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
