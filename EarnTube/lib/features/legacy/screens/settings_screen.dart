import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/app_dialogs.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  final bool startInSearch;

  const SettingsScreen({super.key, this.startInSearch = false});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocus;
  late bool _searching;

  @override
  void initState() {
    super.initState();
    _searching = widget.startInSearch;
    _searchController = TextEditingController();
    _searchFocus = FocusNode();
    if (widget.startInSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool _matches(String terms) {
    final query = _searchController.text.trim().toLowerCase();
    return query.isEmpty || terms.toLowerCase().contains(query);
  }

  Future<void> _changeTheme(BuildContext context, ThemeMode value) async {
    try {
      await ThemeModeStore.set(value);
    } catch (error) {
      if (context.mounted) {
        await showAppErrorDialog(
          context,
          'Could not save your theme preference: $error',
        );
      }
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to access your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) await _logout(context);
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthStorage.clearToken();
      ApiService.clearToken();
      ApiService.isDemoMode = false;
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (error) {
      if (context.mounted) {
        await showAppErrorDialog(context, 'Could not clear the session: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final showAppearance = _matches('appearance theme system light dark device');
    final showLogout = _matches('log out logout account sign out');
    final showAbout = _matches('about earntube information app');
    return Scaffold(
        appBar: AppBar(
          title: _searching
              ? TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  autofocus: widget.startInSearch,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Search settings',
                    border: InputBorder.none,
                    filled: false,
                  ),
                  onChanged: (_) => setState(() {}),
                )
              : const Text('Settings'),
          actions: [
            IconButton(
              tooltip: _searching ? 'Close search' : 'Search settings',
              icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
              onPressed: () {
                setState(() {
                  _searching = !_searching;
                  if (!_searching) _searchController.clear();
                });
                if (_searching) _searchFocus.requestFocus();
              },
            ),
          ],
        ),
        body: ListView(
          children: [
            if (showAppearance)
              ValueListenableBuilder<ThemeMode>(
              valueListenable: ThemeModeStore.mode,
              builder: (context, mode, _) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.palette_outlined),
                      title: const Text('Appearance'),
                      subtitle: Text(switch (mode) {
                        ThemeMode.light => 'Light theme',
                        ThemeMode.dark => 'Dark theme',
                        ThemeMode.system => 'Follow your device settings',
                      }),
                    ),
                    SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.phone_android_rounded), label: Text('System')),
                        ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                        ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                      ],
                      selected: {mode},
                      onSelectionChanged: (selection) {
                        _changeTheme(context, selection.first);
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (showAppearance && (showLogout || showAbout)) const Divider(height: 1),
            if (showLogout) ...[
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log out'),
                onTap: () => _confirmLogout(context),
              ),
              if (showAbout) const Divider(height: 1),
            ],
            if (showAbout)
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('About EarnTube'),
                subtitle: Text(
                  'Some account features require backend endpoints not supplied with this project.',
                ),
              ),
            if (query.isNotEmpty && !showAppearance && !showLogout && !showAbout)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No matching settings')),
              ),
          ],
        ),
      );
  }
}
