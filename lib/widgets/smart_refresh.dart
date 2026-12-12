import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';


class AppRefresher extends StatefulWidget {
  const AppRefresher({
    super.key,
    required this.onRefresh,
    required this.child,
    this.onLoadMore,
    this.enablePullUp = false,
  });

  // Pull-down handler. Return `true` on success, `false` to show the
  // failed state.
  final Future<bool> Function() onRefresh;

  // Pull-up handler (pagination). Return `true` if more data was loaded,
  // `false` when there's nothing left. Ignored unless [enablePullUp] is true.
  final Future<bool> Function()? onLoadMore;

  final bool enablePullUp;

  // The scrollable content (ListView, GridView, CustomScrollView…).
  final Widget child;



  @override
  State<AppRefresher> createState() => _AppRefresherState();
}

class _AppRefresherState extends State<AppRefresher> {
  final RefreshController _controller =
      RefreshController(initialRefresh: false);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    final ok = await widget.onRefresh();
    ok ? _controller.refreshCompleted() : _controller.refreshFailed();
  }

  Future<void> _handleLoad() async {
    final loadMore = widget.onLoadMore;
    if (loadMore == null) {
      _controller.loadComplete();
      return;
    }
    final hasMore = await loadMore();
    hasMore ? _controller.loadComplete() : _controller.loadNoData();
  }

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      controller: _controller,
      enablePullUp: widget.enablePullUp,
      onRefresh: _handleRefresh,
      onLoading: widget.enablePullUp ? _handleLoad : null,
      child: widget.child,
    );
  }
}