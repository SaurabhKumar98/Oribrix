import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';

/// Keep Home (new arrivals / recommended / best sellers) and Discover
/// category cards in sync when cart quantity changes on either tab.
void applyCartItemCount(
  BuildContext context, {
  required String productId,
  required int itemCount,
}) {
  if (productId.isEmpty) return;

  final home = _tryRead<HomeBloc>(context);
  home?.add(
    HomeProductItemCountUpdated(productId: productId, itemCount: itemCount),
  );
  home?.add(
    BestSellerItemCountUpdated(productId: productId, itemCount: itemCount),
  );

  _tryRead<DiscoverBloc>(context)?.add(
    DiscoverRightItemCountUpdated(productId: productId, itemCount: itemCount),
  );
}

T? _tryRead<T extends StateStreamableSource<Object?>>(BuildContext context) {
  try {
    return context.read<T>();
  } catch (_) {
    return null;
  }
}
