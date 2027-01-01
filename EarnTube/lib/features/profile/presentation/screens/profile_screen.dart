// dart, flutter, lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../data/datasources/remote/api_service.dart';
import '../../../../shared/widgets/skeletons.dart';
import 'earn_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with AutomaticKeepAliveClientMixin {
  Map<String, dynamic>? _me;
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
      final m = await ApiService.fetchProfile();
      if (mounted) setState(() => _me = m);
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
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: _error != null
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _ProfileMessage(
                  title: 'Profile unavailable',
                  message: _error!,
                  actionLabel: 'Try again',
                  onAction: _load,
                ),
              ],
            )
          : _me == null
              ? const ListView(
                  padding: EdgeInsets.all(16),
                  children: [ProfileSkeleton()],
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundImage: (_me!['avatar_url'] ?? '').toString().isNotEmpty
                              ? CachedNetworkImageProvider(_me!['avatar_url'])
                              : null,
                          child: (_me!['avatar_url'] ?? '').toString().isEmpty
                              ? const Icon(Icons.person, size: 36)
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _me!['name']?.toString() ?? 'Unnamed account',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('@${_me!['username'] ?? ''}', style: TextStyle(color: Colors.grey[400])),
                              Text(
                                '${_me!['subscriber_count'] ?? 'Unavailable'} subscribers',
                                style: TextStyle(color: Colors.grey[400]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text('Profile editing unavailable'),
                        subtitle: Text(
                          'The connected API does not provide a profile update route.',
                        ),
                      ),
                    ),
                    if ((_me!['email'] ?? '').toString().isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(_me!['email'].toString()),
                      ),
                    if ((_me!['bio'] ?? '').toString().isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: const Text('About you'),
                        subtitle: Text(_me!['bio'].toString()),
                      ),
                    const Divider(height: 32),
                    ListTile(
                      leading: const Icon(Icons.payments_outlined),
                      title: const Text('Creator earnings'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EarnScreen()),
                      ),
                    ),
                    const ListTile(
                      leading: Icon(Icons.video_library_outlined),
                      title: Text('Your videos'),
                      subtitle: Text('Connect the channel videos endpoint to view uploads.'),
                    ),
                  ],
                ),
    );
  }
}

class _ProfileMessage extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ProfileMessage({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 360,
        child: Center(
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
      );
}
