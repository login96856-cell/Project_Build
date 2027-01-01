// dart, flutter, lib/screens/earn_screen.dart
import 'package:flutter/material.dart';
import '../../../../data/datasources/remote/api_service.dart';
import '../../../../shared/widgets/skeletons.dart';

class EarnScreen extends StatefulWidget {
  const EarnScreen({super.key});
  @override
  State<EarnScreen> createState() => _EarnScreenState();
}

class _EarnScreenState extends State<EarnScreen> with AutomaticKeepAliveClientMixin {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await ApiService.fetchEarnings();
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Earn')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _error != null
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  _Message(
                    icon: Icons.wifi_off_outlined,
                    title: 'Earnings are unavailable',
                    message: _error!,
                    actionLabel: 'Try again',
                    onAction: _load,
                  ),
                ],
              )
            : _data == null
                ? const ListView(
                    padding: EdgeInsets.all(16),
                    children: [EarningsSkeleton()],
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _balanceCard(
                        'This month',
                        _amount(_data!['this_month']),
                      ),
                      const SizedBox(height: 12),
                      _balanceCard(
                        'Total earned',
                        _amount(_data!['total']),
                      ),
                      const SizedBox(height: 20),
                      const Text('Payout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ListTile(
                        tileColor: Theme.of(context).cardColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        title: const Text('Payout'),
                        subtitle: const Text('Withdrawal requests are not configured by the connected backend.'),
                        leading: const Icon(Icons.account_balance_wallet_outlined),
                      ),
                      const SizedBox(height: 20),
                      const Text('Monetization status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ListTile(
                        tileColor: Theme.of(context).cardColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        leading: Icon(
                          _data!['monetized'] == true
                              ? Icons.check_circle_outline
                              : _data!['monetized'] == false
                                  ? Icons.pending_outlined
                                  : Icons.help_outline,
                        ),
                        title: Text(
                          _data!['monetized'] == true
                              ? 'Monetized'
                              : _data!['monetized'] == false
                                  ? 'Not yet eligible'
                                  : 'Eligibility unavailable',
                        ),
                        subtitle: Text(
                          'Subscribers: ${_data!['subscribers'] ?? 'Unavailable'} · '
                          'Watch hours: ${_data!['watch_hours'] ?? 'Unavailable'}',
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  String _amount(dynamic value) {
    final amount = value is num
        ? value
        : value is String
            ? num.tryParse(value)
            : null;
    if (amount == null || !amount.isFinite) return 'Unavailable';
    return '₹${amount.toStringAsFixed(2)}';
  }

  Widget _balanceCard(String label, String amount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(amount, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Message({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.onSurface.withOpacity(.55)),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 18),
              FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      );
}
