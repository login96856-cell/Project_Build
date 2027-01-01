// dart, flutter, lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/skeletons.dart';
import '../widgets/app_dialogs.dart';
import 'earn_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? _reportedProfileError;

  void _reportProfileError(Object error) {
    final message = error.toString();
    if (_reportedProfileError == message) return;
    _reportedProfileError = message;
    showAppErrorDialog(context, message);
  }

  Future<void> _load() async {
    try {
      final profile = ref.read(profileProvider);
      if (profile.isLoading && !profile.hasValue) {
        await ref.read(profileProvider.future);
        return;
      }
      await ref.read(profileProvider.notifier).refresh();
    } catch (e) {
      if (mounted) _reportProfileError(e);
    }
  }

  void _openSettings() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));

  void _unavailable(String feature, {String? detail}) {
    showAppUnavailableDialog(
      context,
      detail ?? '$feature is not provided by the connected backend yet.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.earnColors;
    ref.listen(profileProvider, (previous, next) {
      if (next.hasValue) {
        _reportedProfileError = null;
      } else if (next.hasError && previous?.hasError != true) {
        _reportProfileError(next.error!);
      }
    });
    final profile = ref.watch(profileProvider);
    final me = profile.valueOrNull;
    final itemCount = me != null ? 8 : 4;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          itemCount: itemCount,
          itemBuilder: (context, index) {
              if (index == 0) return _topBar(colors);
              if (index == 1) return const SizedBox(height: 4);
              if (index == 2) return _banner(colors, me);
              if (me == null) {
                if (index == 3 && profile.hasError) {
                  return _ProfileMessage(
                    title: 'Profile unavailable',
                    message: 'Check your connection and try again.',
                    actionLabel: 'Try again',
                    onAction: _load,
                  );
                }
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: ProfileSkeleton(),
                );
              }
              switch (index) {
                case 3:
                  return const SizedBox(height: 16);
                case 4:
                  return _section(
                    colors: colors,
                    title: 'YOUR CONTENT',
                    items: [
                      _MenuItemData(icon: Icons.videocam_outlined, iconColor: const Color(0xFFE53935), title: 'Your videos', subtitle: 'Manage your uploads and channel content', onTap: () => _unavailable('Your videos', detail: 'Connect the channel videos endpoint to view uploads.')),
                      _MenuItemData(icon: Icons.slow_motion_video_outlined, iconColor: const Color(0xFF8E5DE7), title: 'Your Shorts', subtitle: 'View and manage your Shorts videos', onTap: () => _unavailable('Shorts management')),
                      _MenuItemData(icon: Icons.video_library_outlined, iconColor: const Color(0xFF3D8BFD), title: 'Playlists', subtitle: 'Organize and view your video collections', onTap: () => _unavailable('Playlists')),
                    ],
                  );
                case 5:
                  return const SizedBox(height: 14);
                case 6:
                  return _section(
                    colors: colors,
                    title: 'CREATOR TOOLS & SETTINGS',
                    items: [
                      _MenuItemData(
                        icon: Icons.payments_outlined,
                        iconColor: EarnTubeBrand.orange,
                        title: 'Creator earnings',
                        subtitle: 'Track monetization, ad revenue & payout options',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const EarnScreen()),
                        ),
                      ),
                      _MenuItemData(
                        icon: Icons.show_chart_rounded,
                        iconColor: Theme.of(context).colorScheme.primary,
                        title: 'Channel analytics',
                        subtitle: 'Analyze views, watch time, and subscriber growth',
                        onTap: () => _unavailable('Channel analytics'),
                      ),
                      _MenuItemData(
                        icon: Icons.settings_outlined,
                        iconColor: const Color(0xFF26A69A),
                        title: 'Creator settings',
                        subtitle: 'Appearance, account & privacy settings',
                        onTap: _openSettings,
                      ),
                    ],
                  );
                case 7:
                  return const SizedBox(height: 24);
                default:
                  return const SizedBox(height: 24);
              }
          },
        ),
      ),
    );
  }

  Widget _topBar(EarnTubeColors colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Row(
        children: [
          const EarnTubeMark(size: 38),
          const SizedBox(width: 10),
          Text('Profile', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: colors.textPrimary, letterSpacing: -0.3)),
          const Spacer(),
          IconButton(icon: Icon(Icons.settings_outlined, color: colors.textPrimary), onPressed: _openSettings),
        ],
      ),
    );
  }

  Widget _banner(EarnTubeColors colors, Map<String, dynamic>? me) {
    final primary = Theme.of(context).colorScheme.primary;
    final name = (me?['name'] ?? '').toString();
    final username = (me?['username'] ?? '').toString();
    final avatarUrl = (me?['avatar_url'] ?? '').toString();
    final subscribers = me?['subscriber_count'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        height: 292,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF17090C),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: primary.withOpacity(.2), blurRadius: 14, offset: const Offset(0, 5)),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _ProfileBannerPainter(primary: primary)),
            Positioned(
              top: 126,
              left: 16,
              right: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    padding: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [EarnTubeBrand.gold, primary], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      boxShadow: [
                        BoxShadow(color: primary.withOpacity(.24), blurRadius: 10),
                      ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: colors.scaffoldBg, shape: BoxShape.circle),
                      child: CircleAvatar(
                        backgroundColor: colors.chipBg,
                        backgroundImage: avatarUrl.isNotEmpty
                            ? CachedNetworkImageProvider(
                                avatarUrl,
                                maxWidth: 264,
                                maxHeight: 264,
                              )
                            : null,
                        child: avatarUrl.isEmpty ? Icon(Icons.person, size: 44, color: colors.textSecondary) : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            me == null ? ' ' : (name.isEmpty ? 'Unnamed account' : name),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.1,
                              shadows: [Shadow(color: Colors.black.withOpacity(.4), blurRadius: 8)],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (me != null) ...[
                            const SizedBox(height: 4),
                            Text('@$username', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(.82))),
                            const SizedBox(height: 5),
                            Text('${subscribers ?? 'Unavailable'} subscribers', style: TextStyle(fontSize: 12.5, color: Colors.white.withOpacity(.72), fontWeight: FontWeight.w500)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 18,
              child: _actionButtons(colors),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons(EarnTubeColors colors) {
    return Row(
      children: [
        Expanded(
          child: _pillButton(
            colors,
            Icons.edit_outlined,
            'Edit Profile',
            () => _unavailable(
              'Profile editing',
              detail: 'The connected API does not provide a profile update route.',
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _pillButton(
            colors,
            Icons.share_outlined,
            'Share Channel',
            () => _unavailable('Sharing your channel'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _pillButton(
            colors,
            Icons.open_in_new_rounded,
            'View Channel',
            () => _unavailable('Public channel view'),
          ),
        ),
      ],
    );
  }

  Widget _pillButton(
    EarnTubeColors colors,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Material(
      color: colors.surface.withOpacity(.96),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: colors.surface.withOpacity(.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(.58), width: 1.1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.12),
                blurRadius: 4,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: colors.textPrimary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section({required EarnTubeColors colors, required String title, required List<_MenuItemData> items}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
        decoration: BoxDecoration(
          color: colors.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 8),
              child: Text(title, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: colors.textSecondary, letterSpacing: 0.6)),
            ),
            for (int i = 0; i < items.length; i++) _menuItem(colors, items[i], showDivider: i != items.length - 1),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(EarnTubeColors colors, _MenuItemData item, {required bool showDivider}) {
    return Column(
      children: [
        InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 30, child: Center(child: Icon(item.icon, size: 23, color: item.iconColor ?? colors.textSecondary))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: colors.textPrimary)),
                      const SizedBox(height: 3),
                      Text(item.subtitle, style: TextStyle(fontSize: 11.8, fontWeight: FontWeight.w400, color: colors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 22, color: colors.textSecondary),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: const EdgeInsets.only(left: 42, top: 2, bottom: 2),
            child: Divider(height: 1, thickness: 0.7, color: colors.border),
          ),
      ],
    );
  }
}

class _ProfileBannerPainter extends CustomPainter {
  final Color primary;

  const _ProfileBannerPainter({required this.primary});

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFF0A0507), primary.withOpacity(.48), const Color(0xFF6D171C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds),
    );

    final warmGlow = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFFB74D).withOpacity(.32), primary.withOpacity(.12), Colors.transparent],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * .73, size.height * .28),
        radius: size.width * .62,
      ));
    canvas.drawRect(bounds, warmGlow);

    final darkWave = Path()
      ..moveTo(0, size.height * .34)
      ..quadraticBezierTo(size.width * .27, size.height * .72, size.width * .54, size.height * .55)
      ..quadraticBezierTo(size.width * .8, size.height * .38, size.width, size.height * .23)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      darkWave,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xBB24080B), Color(0xDD5C1318), Color(0xBB390C0F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds),
    );

    final coralWave = Path()
      ..moveTo(0, size.height * .76)
      ..quadraticBezierTo(size.width * .34, size.height * .43, size.width * .63, size.height * .76)
      ..quadraticBezierTo(size.width * .86, size.height * .99, size.width, size.height * .48)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      coralWave,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF4E1014), Color(0xBFC63A31), Color(0x99F06559)],
          begin: Alignment.centerLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds),
    );

    final trail = Path()
      ..moveTo(size.width * .08, size.height * .68)
      ..quadraticBezierTo(size.width * .38, size.height * .48, size.width * .68, size.height * .05);
    canvas.drawPath(
      trail,
      Paint()
        ..color = const Color(0xFFFFB300).withOpacity(.48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawPath(
      trail,
      Paint()
        ..color = const Color(0xFFFFE082).withOpacity(.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    for (final sparkle in [
      (Offset(size.width * .76, size.height * .18), 3.0),
      (Offset(size.width * .91, size.height * .57), 2.5),
      (Offset(size.width * .38, size.height * .31), 2.0),
    ]) {
      canvas.drawCircle(
        sparkle.$1,
        sparkle.$2,
        Paint()..color = const Color(0xFFFFE082).withOpacity(.8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProfileBannerPainter oldDelegate) => oldDelegate.primary != primary;
}

class _MenuItemData {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  _MenuItemData({required this.icon, this.iconColor, required this.title, required this.subtitle, required this.onTap});
}

class _ProfileMessage extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ProfileMessage({required this.title, required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 300,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_outline, size: 40),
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
          ),
        ),
      );
}
