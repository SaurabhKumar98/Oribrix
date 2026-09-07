import 'package:flutter/material.dart';

class HorizontalPagination {
  final VoidCallback onLoadMore;
  final double threshold;

  late final ScrollController controller;

  HorizontalPagination({required this.onLoadMore, this.threshold = 200}) {
    controller = ScrollController();
    controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (!controller.hasClients) {
      return;
    }

    final position = controller.position;

    if (position.pixels >= position.maxScrollExtent - threshold) {
      onLoadMore();
    }
  }

  void dispose() {
    controller
      ..removeListener(_onScroll)
      ..dispose();
  }
}
