// dart, flutter, lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../../../../data/models/video_model.dart';
import '../../../../data/datasources/remote/api_service.dart';
import '../../../../shared/widgets/video_card.dart';
import '../../../../shared/widgets/video_options_sheet.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../data/datasources/local/search_history_store.dart';
import 'video_screen.dart';

const List<String> kSections = ['All', 'Subscriptions', 'Trending', 'Music', 'Gaming', 'Live'];

class HomeScreen extends StatefulWidget {
  final String initialSection;
  final bool showCategories;

  const HomeScreen({
    super.key,
    this.initialSection = 'All',
    this.showCategories = true,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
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
  late String _section = widget.initialSection;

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load recent searches: $error')),
        );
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
      final next = await ApiService.fetchFeed(
        page: _page,
        section: _section,
        query: _query,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _videos.addAll(next);
        _page++;
        _hasMore = next.isNotEmpty;
        _error = null;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() => _error = error.toString());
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save search history: $error')),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not clear search history: $error')),
        );
      }
    }
  }

  void _toggleSearch() {
    final opening = !_searchOpen;
    setState(() {
      _searchOpen = opening;
    });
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
        if (mounted) {
          setState(() {
            _videos.removeWhere((item) => item.id == video.id);
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: _searchOpen ? 8 : 16,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _searchOpen
              ? TextField(
                  key: const ValueKey('search_field'),
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(fontSize: 16),
                  decoration: const InputDecoration(
                    hintText: 'Search videos',
                    border: InputBorder.none,
                  ),
                  onSubmitted: _submitSearch,
                )
              : Text(
                  widget.initialSection == 'Subscriptions' ? 'Subscriptions' : 'EarnTube',
                  key: const ValueKey('title'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
        actions: [
          IconButton(
            icon: Icon(_searchOpen ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
        ],
        bottom: _searchOpen || !widget.showCategories
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(44),
                child: _loading && _videos.isEmpty
                    ? const CategoryChipsSkeleton()
                    : _SectionSwitchBar(
                        sections: kSections,
                        current: _section,
                        onChanged: _onSectionChanged,
                      ),
              ),
      ),
      body: Column(
        children: [
          if (_searchOpen && _query.isEmpty) _searchHistoryPanel(context),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: _loading && _videos.isEmpty
                  ? ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.all(12),
                      children: const [VideoFeedSkeleton()],
                    )
                  : _videos.isEmpty
                      ? ListView(
                          controller: _scroll,
                          padding: const EdgeInsets.all(12),
                          children: [
                            if (_error != null)
                              _FeedMessage(
                                icon: Icons.wifi_off_outlined,
                                title: 'Couldn’t load videos',
                                message: _error!,
                                actionLabel: 'Try again',
                                onAction: _reload,
                              )
                            else if (!_loading)
                              const _FeedMessage(
                                icon: Icons.video_library_outlined,
                                title: 'No videos yet',
                                message:
                                    'New videos will appear here when available.',
                              )
                            else
                              const VideoFeedSkeleton(),
                          ],
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.all(12),
                          itemCount:
                              _videos.length + (_loading || _error != null ? 1 : 0),
                          itemBuilder: (context, i) {
                            if (i == _videos.length) {
                              if (_error != null) {
                                return _FeedMessage(
                                  icon: Icons.wifi_off_outlined,
                                  title: 'Couldn’t load more videos',
                                  message: _error!,
                                  actionLabel: 'Retry',
                                  onAction: _load,
                                );
                              }
                              return const VideoFeedSkeleton(itemCount: 2);
                            }
                            final video = _videos[i];
                            return VideoCard(
                              video: video,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => VideoScreen(video: video),
                                ),
                              ),
                              onLongPress: () => _showVideoOptions(video),
                              onMoreTap: () => _showVideoOptions(video),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchHistoryPanel(BuildContext context) {
    if (_historyLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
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
              const Expanded(
                child: Text(
                  'Recent searches',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: _clearSearchHistory,
                child: const Text('Clear'),
              ),
            ],
          ),
          ..._searchHistory.map(
            (query) => ListTile(
              dense: true,
              leading: const Icon(Icons.history),
              title: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () {
                _searchCtrl.text = query;
                _searchCtrl.selection = TextSelection.collapsed(
                  offset: _searchCtrl.text.length,
                );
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

  const _FeedMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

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
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(.6)),
                ),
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

class _SectionSwitchBar extends StatelessWidget {
  final List<String> sections;
  final String current;
  final ValueChanged<String> onChanged;
  const _SectionSwitchBar({required this.sections, required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final s = sections[i];
          final selected = s == current;
          return ChoiceChip(
            label: Text(s),
            selected: selected,
            onSelected: (_) => onChanged(s),
            selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
            labelStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 13,
            ),
            backgroundColor: Theme.of(context).cardColor,
            shape: const StadiumBorder(),
          );
        },
      ),
    );
  }
}
