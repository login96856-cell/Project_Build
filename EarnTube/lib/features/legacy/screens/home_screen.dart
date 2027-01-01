// dart, flutter, lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/video_grid_card.dart';
import '../widgets/video_options_sheet.dart';
import '../widgets/skeletons.dart';
import '../widgets/app_dialogs.dart';
import '../services/search_history_store.dart';
import 'video_screen.dart';

const List<String> kSections = ['All', 'Trending', 'Music', 'Gaming', 'Live'];

const Map<String, IconData> kSectionIcons = {
  'All': Icons.check_rounded,
  'Trending': Icons.local_fire_department_rounded,
  'Music': Icons.music_note_rounded,
  'Gaming': Icons.sports_esports_rounded,
  'Live': Icons.sensors_rounded,
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  final List<VideoModel> _videos = [];
  final ScrollController _scroll = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  int _generation = 0;
  Future<void>? _activeLoad;
  bool _searchOpen = false;
  bool _historyLoading = false;
  List<String> _searchHistory = [];
  String _query = '';
  String _section = 'All';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    _load();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) _load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadSearchHistory() async {
    setState(() => _historyLoading = true);
    try {
      final history = await SearchHistoryStore.read();
      if (mounted) setState(() => _searchHistory = history);
    } catch (error) {
      if (mounted) {
        await showAppErrorDialog(context, 'Could not load recent searches: $error');
      }
    } finally {
      if (mounted) setState(() => _historyLoading = false);
    }
  }

  Future<void> _load() {
    final activeLoad = _activeLoad;
    if (activeLoad != null) return activeLoad;
    if (!_hasMore) return Future<void>.value();
    final generation = _generation;
    setState(() => _loading = true);
    final request = _performLoad(generation);
    _activeLoad = request;
    return request;
  }

  Future<void> _performLoad(int generation) async {
    try {
      final next = await ApiService.fetchFeed(page: _page, section: _section, query: _query);
      if (!mounted || generation != _generation) return;
      final existingIds = _videos.map((video) => video.id).toSet();
      setState(() {
        _videos.addAll(next.where((video) => existingIds.add(video.id)));
        _page++;
        _hasMore = next.isNotEmpty;
        _error = null;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() => _error = error.toString());
      await showAppErrorDialog(context, error.toString());
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
      _activeLoad = null;
    }
  }

  Future<void> _reload() async {
    final activeLoad = _activeLoad;
    _generation++;
    setState(() {
      _page = 1;
      _hasMore = true;
      _videos.clear();
      _error = null;
      _loading = activeLoad != null;
    });
    if (activeLoad != null) {
      await activeLoad;
      if (!mounted) return;
      setState(() => _loading = false);
    }
    await _load();
  }

  Future<void> _submitSearch(String value) async {
    final query = value.trim();
    setState(() => _query = query);
    if (query.isNotEmpty) {
      try {
        await SearchHistoryStore.add(query);
        if (!mounted) return;
        await _loadSearchHistory();
      } catch (error) {
        if (mounted) {
          await showAppErrorDialog(
            context,
            'Could not save search history: $error',
          );
        }
      }
    }
    if (mounted) await _reload();
  }

  Future<void> _clearSearchHistory() async {
    try {
      await SearchHistoryStore.clear();
      if (mounted) setState(() => _searchHistory = []);
    } catch (error) {
      if (mounted) {
        await showAppErrorDialog(
          context,
          'Could not clear search history: $error',
        );
      }
    }
  }

  void _toggleSearch() {
    final opening = !_searchOpen;
    setState(() => _searchOpen = opening);
    if (opening) {
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) _searchFocus.requestFocus();
      });
    } else {
      _searchCtrl.clear();
      _searchFocus.unfocus();
      _query = '';
      _reload();
    }
  }

  void _onSectionChanged(String section) {
    if (section == _section) return;
    setState(() => _section = section);
    _reload();
  }

  void _showVideoOptions(VideoModel video) {
    showVideoOptionsSheet(
      context,
      video,
      onNotInterested: () {
        if (mounted) setState(() => _videos.removeWhere((item) => item.id == video.id));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = context.earnColors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _topBar(colors),
            if (!_searchOpen) ...[
              const SizedBox(height: 10),
              _loading && _videos.isEmpty ? const CategoryChipsSkeleton() : _categoryChips(colors),
            ],
            if (_searchOpen && _query.isEmpty) _searchHistoryPanel(context),
            Expanded(
              child: CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                slivers: [
                  if (!_searchOpen) ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 14)),
                    SliverToBoxAdapter(child: _promoBanner(colors)),
                    const SliverToBoxAdapter(child: SizedBox(height: 18)),
                  ] else
                    const SliverToBoxAdapter(child: SizedBox(height: 4)),
                  ..._feedSlivers(colors),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _feedSlivers(EarnTubeColors colors) {
    if (_loading && _videos.isEmpty) {
      return const [
        SliverPadding(padding: EdgeInsets.all(12), sliver: SliverToBoxAdapter(child: VideoFeedSkeleton())),
      ];
    }
    if (_videos.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: _error != null
              ? _FeedMessage(
                  icon: Icons.wifi_off_outlined,
                  title: 'Couldn\u2019t load videos',
                  message: 'Check your connection and try again.',
                  actionLabel: 'Try again',
                  onAction: _reload,
                )
              : (_loading
                  ? const VideoFeedSkeleton()
                  : const _FeedMessage(
                      icon: Icons.video_library_outlined,
                      title: 'No videos yet',
                      message: 'New videos will appear here when available.',
                    )),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 18,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              final video = _videos[i];
              return VideoGridCard(
                video: video,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => VideoScreen(video: video))),
                onLongPress: () => _showVideoOptions(video),
                onMoreTap: () => _showVideoOptions(video),
              );
            },
            childCount: _videos.length,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
          child: _error != null
              ? _FeedMessage(icon: Icons.wifi_off_outlined, title: 'Couldn\u2019t load more videos', message: 'Try again to continue watching.', actionLabel: 'Retry', onAction: _load)
              : (_loading ? const VideoFeedSkeleton(itemCount: 2) : const SizedBox.shrink()),
        ),
      ),
    ];
  }

  Widget _topBar(EarnTubeColors colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final searchWidth = (constraints.maxWidth - 48).clamp(0.0, double.infinity);
          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      AnimatedOpacity(
                        opacity: _searchOpen ? 0 : 1,
                        duration: const Duration(milliseconds: 120),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            EarnTubeMark(size: 40),
                            SizedBox(width: 10),
                            EarnTubeWordmark(fontSize: 22),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AnimatedContainer(
                          width: _searchOpen ? searchWidth : 0,
                          height: 46,
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeInOutCubic,
                          decoration: BoxDecoration(
                            color: _searchOpen ? colors.surface : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _searchOpen ? colors.border : Colors.transparent,
                            ),
                            boxShadow: _searchOpen
                                ? [
                                    BoxShadow(
                                      color: colors.shadow.withOpacity(.07),
                                      blurRadius: 12,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : const [],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: _searchOpen
                                ? TextField(
                                    key: const ValueKey('search_field'),
                                    controller: _searchCtrl,
                                    focusNode: _searchFocus,
                                    textInputAction: TextInputAction.search,
                                    autocorrect: false,
                                    style: TextStyle(fontSize: 15, color: colors.textPrimary),
                                    decoration: InputDecoration(
                                      hintText: 'Search videos',
                                      border: InputBorder.none,
                                      filled: false,
                                      isDense: true,
                                      prefixIcon: Icon(Icons.search_rounded, color: colors.textSecondary, size: 21),
                                      suffixIcon: IconButton(
                                        tooltip: 'Close search',
                                        onPressed: _toggleSearch,
                                        icon: Icon(Icons.close_rounded, color: colors.textSecondary, size: 19),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                                    ),
                                    onSubmitted: _submitSearch,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: _searchOpen ? 'Submit search' : 'Search videos',
                icon: Icon(Icons.search_rounded, color: colors.textPrimary, size: 25),
                onPressed: _searchOpen ? () => _submitSearch(_searchCtrl.text) : _toggleSearch,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _categoryChips(EarnTubeColors colors) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: kSections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final section = kSections[i];
          final selected = section == _section;
          return GestureDetector(
            onTap: () => _onSectionChanged(section),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? Theme.of(context).colorScheme.primary : colors.chipBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(kSectionIcons[section], size: 16, color: selected ? Colors.white : colors.textPrimary),
                  const SizedBox(width: 5),
                  Text(
                    section,
                    style: TextStyle(color: selected ? Colors.white : colors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _promoBanner(EarnTubeColors colors) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: colors.surfaceAlt,
          border: Border.all(color: colors.border, width: 1.2),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Watch \u2022 Like \u2022 Earn', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: colors.textPrimary)),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 12.5, color: colors.textSecondary, fontWeight: FontWeight.w500),
                      children: [
                        const TextSpan(text: 'Turn your time into '),
                        TextSpan(text: 'earnings', style: TextStyle(color: primary, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationColor: primary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [BoxShadow(color: primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text('Start watching', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: SizedBox(
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: -0.08,
                      child: Container(
                        width: 64,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(colors: EarnTubeBrand.buttonGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                          boxShadow: [BoxShadow(color: primary.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))],
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 38),
                      ),
                    ),
                    Positioned(top: 2, right: 8, child: _coin(20)),
                    Positioned(bottom: 2, left: 4, child: _coin(16)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coin(double size) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [Color(0xFFFFF176), Color(0xFFFFB300), Color(0xFFF57F17)]),
        ),
        alignment: Alignment.center,
        child: Text('\$', style: TextStyle(color: const Color(0xFFB26A00), fontSize: size * 0.52, fontWeight: FontWeight.w900)),
      );

  Widget _searchHistoryPanel(BuildContext context) {
    if (_historyLoading) {
      return const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator());
    }
    if (_searchHistory.isEmpty) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 220),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Row(
            children: [
              const Expanded(child: Text('Recent searches', style: TextStyle(fontWeight: FontWeight.w600))),
              TextButton(onPressed: _clearSearchHistory, child: const Text('Clear')),
            ],
          ),
          ..._searchHistory.map(
            (query) => ListTile(
              dense: true,
              leading: const Icon(Icons.history),
              title: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () {
                _searchCtrl.text = query;
                _searchCtrl.selection = TextSelection.collapsed(offset: _searchCtrl.text.length);
                _submitSearch(query);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _FeedMessage({required this.icon, required this.title, required this.message, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 360,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 38, color: Theme.of(context).colorScheme.onSurface.withOpacity(.55)),
                const SizedBox(height: 16),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(.6))),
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
