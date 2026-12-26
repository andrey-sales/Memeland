import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/gif_feed.dart';
import '../widgets/about_app.dart';
import '../widgets/feed_message.dart';
import '../widgets/gif_tile.dart';
import '../widgets/search_field.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _onScroll(Notification notification) {
    final metrics = switch (notification) {
      ScrollNotification(:final metrics) => metrics,
      ScrollMetricsNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics != null &&
        metrics.axis == Axis.vertical &&
        metrics.extentAfter < 600) {
      context.read<GifFeed>().loadMore();
    }
    return false;
  }

  void _fillScreen() {
    if (!mounted || !_scroll.hasClients) return;
    if (_scroll.position.extentAfter < 600) context.read<GifFeed>().loadMore();
  }

  void _search(String text) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    context.read<GifFeed>().search(text);
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<GifFeed>();
    final gifs = feed.gifs;
    WidgetsBinding.instance.addPostFrameCallback((_) => _fillScreen());

    return Scaffold(
      appBar: AppBar(
        title: const Text('MemeLand'),
        actions: [
          IconButton(
            tooltip: 'Sobre o aplicativo',
            icon: const Icon(Icons.info_outline),
            onPressed: () => showAboutApp(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SearchField(onSearch: _search),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: feed.refresh,
        child: NotificationListener<Notification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (gifs.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _placeholder(feed),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.all(6),
                  sliver: SliverMasonryGrid.extent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childCount: gifs.length,
                    itemBuilder: (_, index) => GifTile(
                      key: ValueKey(gifs[index].id),
                      gif: gifs[index],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _footer(feed)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(GifFeed feed) {
    if (feed.failed) {
      return FeedMessage(
        text: 'Não deu para carregar os memes.\nConfira sua conexão.',
        onRetry: feed.retry,
      );
    }
    if (feed.finished) {
      return FeedMessage(text: 'Nada encontrado para "${feed.query}".');
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget _footer(GifFeed feed) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            if (feed.failed)
              TextButton(
                onPressed: feed.retry,
                child: const Text('Tentar de novo'),
              )
            else if (feed.loading)
              const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Image.asset(
              'assets/images/logo2.png',
              width: 110,
              semanticLabel: 'Powered by GIPHY',
            ),
          ],
        ),
      ),
    );
  }
}
