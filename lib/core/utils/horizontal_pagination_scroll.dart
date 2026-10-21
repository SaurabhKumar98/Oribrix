import 'dart:async';
import 'package:flutter/material.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class HorizontalPaginatedScroll extends StatefulWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;
  final double itemSpacing;
  final double triggerOffsetPercentage;
  final ScrollPhysics? physics;

  const HorizontalPaginatedScroll({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.isLoadingMore,
    this.itemSpacing = 2,
    this.triggerOffsetPercentage = 0.8,
    this.physics,
  });

  @override
  State<HorizontalPaginatedScroll> createState() =>
      _HorizontalPaginatedScrollState();
}

class _HorizontalPaginatedScrollState extends State<HorizontalPaginatedScroll> {
  late ScrollController _scrollController;
  Timer? _debounceTimer;
  double _lastOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    _scrollController.addListener(() {
      final currentOffset = _scrollController.offset;
      final isScrollingRight = currentOffset > _lastOffset;
      _lastOffset = currentOffset;
      if (!isScrollingRight) return;

      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 120), () {
        if (!_scrollController.hasClients) return;

        final position = _scrollController.position;

        if (position.pixels >=
                position.maxScrollExtent * widget.triggerOffsetPercentage &&
            !widget.isLoadingMore) {
          widget.onLoadMore();
        }
      });
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: widget.physics ?? const ClampingScrollPhysics(),
      itemCount: widget.itemCount + (widget.isLoadingMore ? 1 : 0),
      separatorBuilder: (_, __) => SizedBox(width: widget.itemSpacing),
      itemBuilder: (context, index) {
        if (index == widget.itemCount && widget.isLoadingMore) {
          return SizedBox(
            width: 60,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.appTheme.primary,
              ),
            ),
          );
        }
        return widget.itemBuilder(context, index);
      },
    );
  }
}