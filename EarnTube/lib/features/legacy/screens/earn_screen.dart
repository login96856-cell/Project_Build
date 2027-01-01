import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_dialogs.dart';

class EarnScreen extends StatefulWidget {
  const EarnScreen({super.key});

  @override
  State<EarnScreen> createState() => _EarnScreenState();
}

class _EarnScreenState extends State<EarnScreen>
    with AutomaticKeepAliveClientMixin {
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
      final data = await ApiService.fetchEarnings();
      if (mounted) setState(() => _data = data);
    } catch (error) {
      if (mounted && _data == null) {
        setState(() => _error = error.toString());
        await showAppErrorDialog(context, error.toString());
      } else if (mounted) {
        await showAppErrorDialog(
          context,
          'Could not refresh earnings: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = context.earnColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = colors.textPrimary;
    final secondary = colors.textSecondary;
    final card = colors.surfaceAlt;
    final border = colors.border;
    final data = _data;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _topBar(primary, secondary),
            Expanded(
              child: data == null && _loading
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: ClampingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.all(16),
                        children: const [
                          SizedBox(height: 100),
                          Center(child: CircularProgressIndicator()),
                        ],
                      )
                    : data == null && _error != null
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: ClampingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.all(24),
                            children: [
                              _ErrorMessage(
                                message: 'Check your connection and try again.',
                                onRetry: _load,
                              ),
                            ],
                          )
                        : ListView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: ClampingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                            children: [
                              _sectionTitle('Earn', primary),
                              const SizedBox(height: 10),
                              _thisMonthCard(
                                data ?? const {},
                                card,
                                border,
                                primary,
                                secondary,
                                isDark,
                              ),
                              const SizedBox(height: 12),
                              _totalEarnedCard(
                                data ?? const {},
                                card,
                                border,
                                primary,
                                secondary,
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.only(left: 2),
                                child: Text(
                                  'Updated ${_updatedLabel()}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              _sectionTitle('Payout', primary),
                              const SizedBox(height: 10),
                              _payoutCard(
                                context,
                                data ?? const {},
                                card,
                                border,
                                primary,
                                secondary,
                              ),
                              const SizedBox(height: 22),
                              _sectionTitle('Monetization status', primary),
                              const SizedBox(height: 10),
                              _monetizationCard(
                                context,
                                data ?? const {},
                                card,
                                border,
                                primary,
                                secondary,
                                isDark,
                              ),
                              const SizedBox(height: 22),
                              _sectionTitle('Ways to Earn', primary),
                              const SizedBox(height: 10),
                              _waysToEarn(data ?? const {}, card, border, primary, secondary),
                            ],
                          ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(Color primary, Color secondary) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          const EarnTubeMark(size: 38),
          const SizedBox(width: 10),
          Text(
            'Earn',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: primary,
              letterSpacing: -.3,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Earnings information',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Earnings and payout details come from your account API.'),
              ),
            ),
            icon: Icon(Icons.info_outline_rounded, size: 24, color: secondary),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, Color color) => Text(
        title,
        style: TextStyle(
          fontSize: 16.5,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: -.2,
        ),
      );

  Widget _thisMonthCard(
    Map<String, dynamic> data,
    Color card,
    Color border,
    Color primary,
    Color secondary,
    bool isDark,
  ) {
    final amount = _amount(data['this_month']);
    final change = _percentage(data['month_change']);
    final trend = data['trend'];
    final trendValues = trend is List
        ? trend.whereType<num>().where((value) => value.isFinite).toList()
        : const <num>[];
    return _card(
      card,
      border,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('This month', style: _titleStyle(primary)),
                const SizedBox(height: 4),
                Text('Estimated Revenue', style: _captionStyle(secondary)),
              ],
            ),
          ),
          if (trendValues.length > 1) ...[
            SizedBox(
              width: 58,
              height: 34,
              child: CustomPaint(
                painter: _MiniSparklinePainter(
                  isDark: isDark,
                  values: trendValues,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: _amountStyle(primary, 18)),
              const SizedBox(height: 3),
              Text(
                change ?? 'From account data',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: change == null
                      ? secondary
                      : change.startsWith('-')
                          ? const Color(0xFFE35D6A)
                          : const Color(0xFF34A853),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalEarnedCard(
    Map<String, dynamic> data,
    Color card,
    Color border,
    Color primary,
    Color secondary,
  ) {
    return _card(
      card,
      border,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total earned', style: _titleStyle(primary)),
                const SizedBox(height: 4),
                Text('Lifetime Revenue', style: _captionStyle(secondary)),
              ],
            ),
          ),
          const Icon(Icons.monetization_on_outlined, color: Color(0xFFF59E0B), size: 24),
          const SizedBox(width: 8),
          Text(_amount(data['total']), style: _amountStyle(primary, 18)),
        ],
      ),
    );
  }

  Widget _payoutCard(
    BuildContext context,
    Map<String, dynamic> data,
    Color card,
    Color border,
    Color primary,
    Color secondary,
  ) {
    final payout = data['available_for_payout'];
    final method = data['payout_method'];
    final lastPayout = data['last_payout'];
    return _card(
      card,
      border,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 22, color: primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Available for Payout',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: primary),
                ),
              ),
              Text(_amount(payout), style: _amountStyle(primary, 19)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton(
              onPressed: null,
              child: const Text('Withdrawals not connected'),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Payout history',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: secondary),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 22, color: secondary),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, thickness: .8, color: border),
          const SizedBox(height: 10),
          Text(
            'Payout method: ${method is String && method.isNotEmpty ? method : 'Unavailable'}'
            '${lastPayout is String && lastPayout.isNotEmpty ? ' · Last payout: $lastPayout' : ''}',
            style: TextStyle(fontSize: 11.8, color: secondary),
          ),
        ],
      ),
    );
  }

  Widget _monetizationCard(
    BuildContext context,
    Map<String, dynamic> data,
    Color card,
    Color border,
    Color primary,
    Color secondary,
    bool isDark,
  ) {
    final monetized = data['monetized'];
    final success = isDark ? const Color(0xFF34C759) : const Color(0xFF2E7D32);
    final statusColor = monetized == true ? success : secondary;
    final status = monetized == true
        ? 'EarnTube Partner • Active'
        : monetized == false
            ? 'Not yet eligible'
            : 'Eligibility unavailable';
    return _card(
      card,
      border,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                monetized == true ? Icons.verified_user_outlined : Icons.help_outline_rounded,
                color: statusColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  status,
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _metricRow('Subscribers', data['subscribers'], data['subscriber_goal'], primary, secondary, statusColor),
          const SizedBox(height: 8),
          _metricRow('Watch hours', data['watch_hours'], data['watch_hours_goal'], primary, secondary, statusColor),
          const SizedBox(height: 12),
          Divider(height: 1, thickness: .8, color: border),
          const SizedBox(height: 10),
          Text(
            monetized == true
                ? 'Your channel is currently monetized.'
                : 'Monetization details are provided by your account API.',
            style: TextStyle(fontSize: 12, color: secondary),
          ),
        ],
      ),
    );
  }

  Widget _metricRow(
    String label,
    dynamic value,
    dynamic goal,
    Color primary,
    Color secondary,
    Color status,
  ) {
    final formattedValue = _count(value);
    final formattedGoal = _count(goal);
    final complete = value is num && goal is num && goal > 0 && value >= goal;
    return Row(
      children: [
        Expanded(flex: 5, child: Text(label, style: TextStyle(fontSize: 13, color: secondary))),
        Expanded(
          flex: 4,
          child: Text(
            formattedGoal == 'Unavailable'
                ? formattedValue
                : '$formattedValue / $formattedGoal',
            style: TextStyle(fontSize: 13, color: primary, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          flex: 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                complete ? 'Completed' : ' ',
                style: TextStyle(fontSize: 12, color: status, fontWeight: FontWeight.w600),
              ),
              if (complete) ...[
                const SizedBox(width: 3),
                Icon(Icons.check_rounded, size: 15, color: status),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _waysToEarn(
    Map<String, dynamic> data,
    Color card,
    Color border,
    Color primary,
    Color secondary,
  ) {
    final items = [
      ('Watch Page Ads', data['watch_page_ads']),
      ('Shorts Feed Ads', data['shorts_feed_ads']),
      ('Creator Rewards', data['creator_rewards']),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final item in items)
            Container(
              width: 148,
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.$1, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: primary)),
                  const SizedBox(height: 6),
                  Text(
                    _amount(item.$2),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: secondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(
    Color color,
    Color border, {
    required Widget child,
    required EdgeInsetsGeometry padding,
  }) =>
      Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: child,
      );

  TextStyle _titleStyle(Color color) => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: color,
      );

  TextStyle _captionStyle(Color color) => TextStyle(
        fontSize: 12.5,
        color: color,
        fontWeight: FontWeight.w500,
      );

  TextStyle _amountStyle(Color color, double size) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: color,
      );

  String _amount(dynamic value) {
    final amount = value is num ? value : value is String ? num.tryParse(value) : null;
    if (amount == null || !amount.isFinite) return 'Unavailable';
    return '₹${amount.toStringAsFixed(2)}';
  }

  String _count(dynamic value) {
    if (value is num && value.isFinite) return value.toStringAsFixed(0);
    if (value is String && value.trim().isNotEmpty) return value;
    return 'Unavailable';
  }

  String? _percentage(dynamic value) {
    final amount = value is num ? value : value is String ? num.tryParse(value) : null;
    if (amount == null || !amount.isFinite) return null;
    final prefix = amount > 0 ? '+' : '';
    return '$prefix${amount.toStringAsFixed(1)}% vs last month';
  }

  String _updatedLabel() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          children: [
            Icon(Icons.wifi_off_outlined, size: 40, color: context.earnColors.textSecondary),
            const SizedBox(height: 16),
            Text('Earnings are unavailable', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton.tonal(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      );
}

class _MiniSparklinePainter extends CustomPainter {
  final bool isDark;
  final List<num> values;

  const _MiniSparklinePainter({required this.isDark, required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final lineColor = isDark ? const Color(0xFFD4AF37) : const Color(0xFF2E7D32);
    final minValue = values.reduce((a, b) => a < b ? a : b).toDouble();
    final maxValue = values.reduce((a, b) => a > b ? a : b).toDouble();
    final range = maxValue - minValue;
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          w * i / (values.length - 1),
          h * (.85 - (range == 0 ? .5 : (values[i] - minValue) / range) * .7),
        ),
    ];
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      line.cubicTo(
        previous.dx + (current.dx - previous.dx) / 3,
        previous.dy,
        current.dx - (current.dx - previous.dx) / 3,
        current.dy,
        current.dx,
        current.dy,
      );
    }
    final fill = Path.from(line)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          colors: [lineColor.withOpacity(.24), lineColor.withOpacity(0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniSparklinePainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.values != values;
}
