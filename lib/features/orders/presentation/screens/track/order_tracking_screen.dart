import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/orders/domain/models/track/order_tracking_response_model.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_event.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_state.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/order_map_card.dart';
import 'package:housizy/features/orders/presentation/widgets/track/cancel_order_bottomsheet.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          TrackingBloc(sl<TrackingRepository>())
            ..add(TrackingLoaded(widget.orderId)),
      child: _OrderTrackingView(orderId: widget.orderId),
    );
  }
}

class _OrderTrackingView extends StatefulWidget {
  final String orderId;
  const _OrderTrackingView({required this.orderId});

  @override
  State<_OrderTrackingView> createState() => _OrderTrackingViewState();
}

class _OrderTrackingViewState extends State<_OrderTrackingView> {
  int _selected = 0;
  bool _userSelectedShipment = false;

  Future<void> _openWhatsApp(BuildContext context) async {
    const phoneNumber = '919044442306';
    const name = 'Oribrix Support';
    final message = Uri.encodeComponent(
      'Hi $name, I need help regarding my order.',
    );
    final url = Uri.parse('https://wa.me/$phoneNumber?text=$message');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      AppToast.error(context, 'WhatsApp is not installed');
    }
  }

  Future<void> _callDriver(BuildContext context, String? phone) async {
    if (phone == null || phone.trim().isEmpty) {
      AppToast.error(context, 'Driver number not available');
      return;
    }
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      AppToast.error(context, 'Unable to open dialer');
    }
  }

  Future<void> _refreshTracking(BuildContext context) async {
    final bloc = context.read<TrackingBloc>();
    debugPrint('🗺️ [SCREEN] pull-to-refresh started');
    bloc.add(TrackingLoaded(widget.orderId, isRefresh: true));
    await bloc.stream.firstWhere((s) => !s.loading);
    debugPrint(
      '🗺️ [SCREEN] pull-to-refresh done '
      'dest=${bloc.state.tracking?.destination?.displayAddress}',
    );
  }

  Widget _buildMap(OrderTrackingModel tracking, ShipmentModel? shipment) {
    final shipmentWarehouse = shipment?.warehouse;
    final rootWarehouse = tracking.warehouse;
    final w =
        (shipmentWarehouse != null &&
            OrderMapCard.isValid(
              shipmentWarehouse.latitude,
              shipmentWarehouse.longitude,
            ))
        ? shipmentWarehouse
        : rootWarehouse;
    final dest = tracking.isReturnTrip
        ? tracking.apiDestination
        : tracking.destination;
    final returnPickup = tracking.origin ?? tracking.userLocation;

    debugPrint(
      '🗺️ [SCREEN] warehouse: name=${w?.name} '
      'lat=${w?.latitude} lng=${w?.longitude}',
    );
    debugPrint(
      '🗺️ [SCREEN] destination null=${dest == null} '
      'lat=${dest?.latitude} lng=${dest?.longitude} '
      'rawAddress="${dest?.address}" '
      'displayAddress="${dest?.displayAddress}" '
      'fullName="${dest?.fullName}" '
      'city="${dest?.city}" state="${dest?.state}" '
      'pinCode="${dest?.pinCode}"',
    );

    if (dest == null) {
      debugPrint(
        '🗺️ [SCREEN] ❌ destination object is null — '
        'DELIVERY row cannot show address text from API',
      );
    }

    final LatLng? warehousePoint =
        (w != null && OrderMapCard.isValid(w.latitude, w.longitude))
        ? LatLng(w.latitude, w.longitude)
        : null;

    final bool customerCoordsValid =
        returnPickup != null &&
        OrderMapCard.isValid(returnPickup.latitude, returnPickup.longitude);
    final LatLng? customerPoint = customerCoordsValid
        ? LatLng(returnPickup.latitude, returnPickup.longitude)
        : null;

    final bool dropCoordsValid =
        dest != null && OrderMapCard.isValid(dest.latitude, dest.longitude);
    final LatLng? destinationPoint = dropCoordsValid
        ? LatLng(dest.latitude, dest.longitude)
        : null;

    final LatLng? pickup = tracking.isReturnTrip
        ? customerPoint
        : warehousePoint;
    final LatLng? drop = tracking.isReturnTrip
        ? (destinationPoint ?? warehousePoint)
        : destinationPoint;
    final String? pickupName = tracking.isReturnTrip
        ? returnPickup?.displayAddress
        : w?.name;
    final String? dropAddress = tracking.isReturnTrip
        ? (tracking.apiDestination?.displayAddress ?? w?.address)
        : dest?.displayAddress;

    if (dest != null && !dropCoordsValid) {
      debugPrint(
        '🗺️ [SCREEN] ❌ destination address/coords NOT showing as drop because '
        'lat/lng invalid (lat=${dest.latitude}, lng=${dest.longitude}). '
        'hasDrop will be false so DELIVERY UI row is hidden.',
      );
    }

    debugPrint(
      '🗺️ [SCREEN] pickup valid=${pickup != null}, '
      'drop valid=${drop != null}, '
      'willPassDropAddress="${dest?.displayAddress}"',
    );

    if (pickup == null && drop == null) {
      debugPrint('🗺️ [SCREEN] ❌ BOTH INVALID, map card hidden');
      return _MapUnavailableCard(
        message: 'Location coordinates are not available for this order yet.',
      );
    }

    if (drop == null) {
      debugPrint(
        '🗺️ [SCREEN] ⚠️ map will show WITHOUT delivery pin/address row '
        '(drop is null). pickup-only mode.',
      );
    }

    return OrderMapCard(
      pickup: pickup,
      pickupName: pickupName,
      drop: drop,
      dropAddress: dropAddress,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrackingBloc, TrackingState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          AppToast.success(context, state.successMessage!);
          context.pushReplacement(AppRoutes.dashboard, extra: 2);
          return;
        }
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      buildWhen: (a, b) =>
          a.loading != b.loading ||
          a.isCancelling != b.isCancelling ||
          a.tracking != b.tracking,
      builder: (context, state) {
        if ((state.loading && state.tracking == null) || state.isCancelling) {
          return Scaffold(
            backgroundColor: context.appTheme.background,
            body: const _TrackingSkeleton(),
          );
        }

        final tracking = state.tracking;
        final shipments =
            tracking?.effectiveShipments ?? const <ShipmentModel>[];
        final movingIndex = shipments.indexWhere(_shipmentStillMoving);
        final int index = shipments.isEmpty
            ? 0
            : (_userSelectedShipment
                  ? _selected.clamp(0, shipments.length - 1)
                  : (movingIndex >= 0 ? movingIndex : 0));
        final ShipmentModel? shipment = shipments.isEmpty
            ? null
            : shipments[index];

        final List<TrackingTimelineModel> rawTimeline =
            (shipment != null && shipment.trackingTimeline.isNotEmpty)
            ? shipment.trackingTimeline
            : (tracking?.trackingTimeline ?? const []);

        final shipmentCancelled =
            shipment != null && _shipmentFullyCancelled(shipment);
        final orderOnlyCancelled =
            shipment == null &&
            _isCancelledStatus(tracking?.currentStatus ?? '');
        // A cancelled line item must not wipe the timeline of a product
        // that is still out for delivery.
        final List<TrackingTimelineModel> timeline =
            (shipmentCancelled || orderOnlyCancelled)
            ? _timelineForDisplay(rawTimeline)
            : rawTimeline;

        final isPacked = timeline.any(
          (s) => s.stage.toUpperCase() == 'PACKED' && s.isCompleted,
        );
        final isCancelled = shipmentCancelled || orderOnlyCancelled;
        final isReturn = tracking?.isReturnTrip ?? false;

        final driverPhone =
            shipment?.logistics?.driverDetails?.phone ??
            tracking?.logistics?.driverDetails?.phone;
        final hasDriverPhone =
            driverPhone != null && driverPhone.trim().isNotEmpty;

        final bool multiple = shipments.length > 1;
        final bool showExpressStages =
            _statusKey(tracking?.expressStatus ?? '') == 'MULTIPLE_SHIPMENTS';
        final double? codPayable = shipment != null && _showShipmentCod(shipment)
            ? shipment.codAmount
            : null;

        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppAppBar(title: '${tracking?.orderId}'),
          bottomNavigationBar: (isCancelled || tracking == null)
              ? const SizedBox()
              : isReturn
              ? (hasDriverPhone
                    ? _BottomBar(
                        child: _PressableButton(
                          label: 'Call driver',
                          icon: Icons.call_rounded,
                          filled: true,
                          onTap: () => _callDriver(context, driverPhone),
                        ),
                      )
                    : const SizedBox())
              : _BottomBar(
                  child: _CodPayableBar(
                    amount: codPayable,
                    child: isPacked
                        ? Row(
                            children: [
                              if (hasDriverPhone) ...[
                                Expanded(
                                  child: _PressableButton(
                                    label: 'Call driver',
                                    icon: Icons.call_rounded,
                                    filled: true,
                                    onTap: () =>
                                        _callDriver(context, driverPhone),
                                  ),
                                ),
                                SizedBox(width: context.wp(3)),
                              ],
                              Expanded(
                                child: _PressableButton(
                                  label: 'Get in touch',
                                  icon: Icons.chat_bubble_outline_rounded,
                                  filled: false,
                                  onTap: () => _openWhatsApp(context),
                                ),
                              ),
                            ],
                          )
                        : _PressableButton(
                            label: multiple
                                ? 'Cancel shipment ${index + 1}'
                                : 'Cancel order',
                            icon: Icons.close_rounded,
                            filled: true,
                            color: context.appTheme.error,
                            onTap: shipment == null
                                ? null
                                : () {
                                    final bloc = context.read<TrackingBloc>();
                                    cancelOrderSheet(
                                      context,
                                      orderId: widget.orderId,
                                      shipmentId: shipment.id,
                                      shipmentLabel: multiple
                                          ? 'Shipment ${index + 1}'
                                          : null,
                                      trackingBloc: bloc,
                                    );
                                  },
                          ),
                  ),
                ),
          body: tracking == null
              ? RefreshIndicator(
                  color: context.appTheme.primary,
                  backgroundColor: context.appTheme.background,
                  onRefresh: () => _refreshTracking(context),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    children: [
                      SizedBox(height: context.hp(12)),
                      AppLottie(
                        height: context.hp(30),
                        asset: AppLottieAssets.notFound,
                      ),
                      Center(
                        child: Text(
                          'No Order Details Found',
                          style: TextStyle(
                            fontSize: context.sp(16),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(height: context.hp(2)),
                      Center(
                        child: Text(
                          'Pull down to refresh',
                          style: TextStyle(
                            fontSize: context.sp(12),
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: context.appTheme.primary,
                  backgroundColor: context.appTheme.background,
                  onRefresh: () => _refreshTracking(context),
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      context.wp(4),
                      context.hp(1),
                      context.wp(4),
                      context.hp(3),
                    ),
                    child: Column(
                      children: [
                        _buildMap(tracking, shipment),
                        SizedBox(height: context.hp(2)),
                        if (multiple) ...[
                          _ShipmentTabs(
                            shipments: shipments,
                            selected: index,
                            showExpressStages: showExpressStages,
                            onSelect: (i) {
                              if (i != index || !_userSelectedShipment) {
                                setState(() {
                                  _userSelectedShipment = true;
                                  _selected = i;
                                });
                              }
                            },
                          ),
                          SizedBox(height: context.hp(2)),
                        ],
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          switchInCurve: Curves.easeOut,
                          child: SizedBox(
                            key: ValueKey(index),
                            width: double.infinity,
                            child: Column(
                              children: [
                                if (hasDriverPhone) ...[
                                  _DriverCard(
                                    phone: driverPhone,
                                    onCall: () =>
                                        _callDriver(context, driverPhone),
                                  ),
                                  SizedBox(height: context.hp(2)),
                                ],
                                if (shipment != null &&
                                    _shipmentHasDetails(
                                      shipment,
                                      showExpressStage: showExpressStages,
                                    )) ...[
                                  _ShipmentMetaCard(
                                    shipment: shipment,
                                    showExpressStage: showExpressStages,
                                  ),
                                  SizedBox(height: context.hp(2)),
                                ],
                                if (shipment != null &&
                                    shipment.items.isNotEmpty) ...[
                                  _ItemsCard(
                                    title: multiple
                                        ? 'Items in Shipment ${index + 1}'
                                        : 'Items in this order',
                                    items: shipment.items,
                                  ),
                                  SizedBox(height: context.hp(2)),
                                ],
                                _TimelineCard(
                                  title: isReturn
                                      ? 'Return tracking'
                                      : multiple
                                      ? 'Shipment ${index + 1} Tracking'
                                      : 'Order Tracking',
                                  steps: timeline,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

String _statusKey(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');

bool _isCancelledStatus(String raw) {
  final key = _statusKey(raw);
  return key == 'CANCELLED' || key == 'CANCELED';
}

bool _isDeliveredStatus(String raw) => _statusKey(raw) == 'DELIVERED';

bool _isMovingStatus(String raw) =>
    raw.trim().isNotEmpty &&
    !_isCancelledStatus(raw) &&
    !_isDeliveredStatus(raw);

bool _shipmentStillMoving(ShipmentModel shipment) {
  final itemStatuses = shipment.items
      .map((item) => item.status.trim())
      .where((status) => status.isNotEmpty)
      .toList();
  if (itemStatuses.isNotEmpty) {
    return itemStatuses.any(_isMovingStatus);
  }
  if (shipment.status.trim().isEmpty) return true;
  return _isMovingStatus(shipment.status);
}

bool _showShipmentCod(ShipmentModel shipment) {
  if (shipment.codAmount == null) return false;
  if (_isCancelledStatus(shipment.status)) return false;
  if (_shipmentFullyCancelled(shipment)) return false;
  if (_isDeliveredStatus(shipment.status)) return false;
  return true;
}

String _shipmentAwb(ShipmentModel shipment) {
  final fromLogistics = shipment.logistics?.awbNumber.trim() ?? '';
  if (fromLogistics.isNotEmpty) return fromLogistics;
  return shipment.awbNumber.trim();
}

bool _shipmentHasDetails(
  ShipmentModel shipment, {
  required bool showExpressStage,
}) {
  final stage = showExpressStage && shipment.expressStatus.trim().isNotEmpty;
  return _showShipmentCod(shipment) ||
      stage ||
      _shipmentAwb(shipment).isNotEmpty ||
      shipment.estimatedDelivery.trim().isNotEmpty;
}

bool _shipmentFullyCancelled(ShipmentModel shipment) {
  final itemStatuses = shipment.items
      .map((item) => item.status.trim())
      .where((status) => status.isNotEmpty)
      .toList();
  if (itemStatuses.length == shipment.items.length && itemStatuses.isNotEmpty) {
    return itemStatuses.every(_isCancelledStatus);
  }
  return _isCancelledStatus(shipment.status);
}

String _pretty(String value) {
  final cleaned = value.replaceAll('_', ' ').trim().toLowerCase();

  if (cleaned.isEmpty) {
    return '';
  }

  return cleaned
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

class _ShipmentTabs extends StatelessWidget {
  final List<ShipmentModel> shipments;
  final int selected;
  final bool showExpressStages;
  final ValueChanged<int> onSelect;

  const _ShipmentTabs({
    required this.shipments,
    required this.selected,
    required this.showExpressStages,
    required this.onSelect,
  });

  String _subtitle(ShipmentModel s) {
    final parts = <String>[];

    if (s.items.isNotEmpty) {
      parts.add('${s.items.length} ${s.items.length == 1 ? 'item' : 'items'}');
    }

    final status = _pretty(s.status);

    if (status.isNotEmpty) {
      parts.add(status);
    }

    if (showExpressStages && s.expressStatus.trim().isNotEmpty) {
      parts.add(_pretty(s.expressStatus));
    }

    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return SizedBox(
      height: context.hp(7.4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: shipments.length,
        separatorBuilder: (_, __) => SizedBox(width: context.wp(2.5)),
        itemBuilder: (context, i) {
          final bool active = i == selected;
          final subtitle = _subtitle(shipments[i]);

          return _PressableScale(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1),
              ),
              decoration: BoxDecoration(
                color: active ? theme.navy : theme.white,
                borderRadius: BorderRadius.circular(context.radius(18)),
                border: Border.all(
                  color: active ? theme.navy : theme.border,
                  width: 1,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: theme.navy.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shipment ${i + 1}',
                    style: TextStyle(
                      fontSize: context.sp(13.5),
                      fontWeight: FontWeight.w800,
                      color: active ? Colors.white : theme.textPrimary,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    SizedBox(height: context.hp(0.2)),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(10.5),
                        fontWeight: FontWeight.w600,
                        color: active
                            ? Colors.white.withValues(alpha: 0.85)
                            : theme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ShipmentMetaCard extends StatelessWidget {
  final ShipmentModel shipment;
  final bool showExpressStage;

  const _ShipmentMetaCard({
    required this.shipment,
    required this.showExpressStage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final rows = <(String, String)>[];

    if (showExpressStage && shipment.expressStatus.trim().isNotEmpty) {
      rows.add(('Stage', _pretty(shipment.expressStatus)));
    }

    final awb = _shipmentAwb(shipment);
    if (awb.isNotEmpty) {
      rows.add(('AWB', awb));
    }

    final eta = shipment.estimatedDelivery.trim();
    if (eta.isNotEmpty) {
      rows.add(('ETA', eta));
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4.5)),
      decoration: _cardDecoration(context),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w600,
                      color: theme.textSecondary,
                    ),
                  ),
                ),
                SizedBox(width: context.wp(3)),
                Flexible(
                  child: Text(
                    rows[i].$2,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: context.sp(13.5),
                      fontWeight: FontWeight.w800,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (i != rows.length - 1) ...[
              SizedBox(height: context.hp(1.1)),
              Divider(height: 1, color: theme.border),
              SizedBox(height: context.hp(1.1)),
            ],
          ],
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  final String title;
  final List<ShipmentItemModel> items;

  const _ItemsCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4.5)),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: context.sp(18),
                decoration: BoxDecoration(
                  color: theme.navy,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(width: context.wp(2.5)),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.hp(1.6)),
          for (int i = 0; i < items.length; i++) ...[
            _ItemRow(item: items[i]),
            if (i != items.length - 1)
              Padding(
                padding: EdgeInsets.symmetric(vertical: context.hp(1.2)),
                child: Divider(height: 1, color: theme.border),
              ),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final ShipmentItemModel item;

  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final double size = context.wp(15);
    final statusLabel = _pretty(item.status);
    final cancelled = _isCancelledStatus(item.status);

    return Opacity(
      opacity: cancelled ? 0.6 : 1,
      child: Row(
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(context.wp(1.2)),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(context.radius(14)),
              border: Border.all(color: theme.border, width: 0.6),
            ),
            child: AppCachedImage(
              imageUrl: item.image,
              width: size,
              height: size,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: theme.textPrimary,
                    decoration: cancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                SizedBox(height: context.hp(0.4)),
                Text(
                  'Qty: ${item.quantity}',
                  style: TextStyle(
                    fontSize: context.sp(11.5),
                    fontWeight: FontWeight.w600,
                    color: theme.textSecondary,
                  ),
                ),
                if (statusLabel.isNotEmpty) ...[
                  SizedBox(height: context.hp(0.5)),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w800,
                      color: cancelled ? theme.error : theme.navy,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  final String phone;
  final VoidCallback onCall;
  const _DriverCard({required this.phone, required this.onCall});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Container(
            width: context.wp(12),
            height: context.wp(12),
            decoration: BoxDecoration(
              color: theme.navy.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_rounded,
              color: theme.navy,
              size: context.sp(26),
            ),
          ),
          SizedBox(width: context.wp(3.5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your delivery partner',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
                SizedBox(height: context.hp(0.3)),
                Text(
                  phone,
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _PressableScale(
            onTap: onCall,
            child: Container(
              padding: EdgeInsets.all(context.wp(3)),
              decoration: BoxDecoration(
                color: theme.navy,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.call_rounded,
                color: Colors.white,
                size: context.sp(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _isCancelledStep(TrackingTimelineModel step) {
  final stage = step.stage.trim().toUpperCase();
  final title = step.title.trim().toUpperCase();
  return stage.contains('CANCEL') ||
      stage == 'RETURN_REJECTED' ||
      title.contains('CANCEL');
}

String _stepTitle(TrackingTimelineModel step) {
  final title = step.title.trim();
  if (title.isNotEmpty) return title;
  return _pretty(step.stage);
}

/// Drop future statuses after a completed cancel so the rail ends on Cancel.
List<TrackingTimelineModel> _timelineForDisplay(
  List<TrackingTimelineModel> steps,
) {
  if (steps.isEmpty) return steps;

  final cancelIndex = steps.indexWhere(
    (s) => _isCancelledStep(s) && s.isCompleted,
  );
  if (cancelIndex < 0) {
    // Fallback: cancel present but flag missing — still stop at cancel.
    final softIndex = steps.indexWhere(_isCancelledStep);
    if (softIndex < 0) return steps;
    return [
      ...steps.take(softIndex).where((s) => s.isCompleted),
      steps[softIndex],
    ];
  }

  return [
    ...steps.take(cancelIndex).where((s) => s.isCompleted),
    steps[cancelIndex],
  ];
}

class _TimelineSteps extends StatelessWidget {
  final List<TrackingTimelineModel> steps;
  const _TimelineSteps({required this.steps});

  @override
  Widget build(BuildContext context) {
    final activeIndex = steps.indexWhere((s) => !s.isCompleted);
    return Column(
      children: [
        for (int i = 0; i < steps.length; i++)
          _TimelineRow(
            step: steps[i],
            isLast: i == steps.length - 1,
            isActive: i == activeIndex,
            nextCompleted: i + 1 < steps.length && steps[i + 1].isCompleted,
          ),
      ],
    );
  }
}

class _TimelineCard extends StatelessWidget {
  final String title;
  final List<TrackingTimelineModel> steps;
  const _TimelineCard({required this.title, required this.steps});

  TrackingTimelineModel? get _latestStatus {
    if (steps.isEmpty) return null;
    for (int i = steps.length - 1; i >= 0; i--) {
      if (steps[i].isCompleted) return steps[i];
    }
    return steps.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final current = _latestStatus;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        context.wp(4),
        context.hp(2),
        context.wp(4),
        context.hp(1.2),
      ),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: theme.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          if (current != null) ...[
            SizedBox(height: context.hp(1.2)),
            // _CurrentStatusBanner(step: current),
            // SizedBox(height: context.hp(1.8)),
            Divider(height: 1, color: theme.border.withValues(alpha: 0.8)),
            SizedBox(height: context.hp(1.6)),
          ] else
            SizedBox(height: context.hp(1.6)),
          _TimelineSteps(steps: steps),
        ],
      ),
    );
  }
}

class _CurrentStatusBanner extends StatelessWidget {
  final TrackingTimelineModel step;
  const _CurrentStatusBanner({required this.step});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final cancelled = _isCancelledStep(step);
    final color = cancelled ? theme.error : theme.success;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3.2),
        vertical: context.hp(1.2),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.radius(10)),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: context.wp(8),
            height: context.wp(8),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(
              cancelled ? Icons.close_rounded : Icons.check_rounded,
              size: context.sp(14),
              color: Colors.white,
            ),
          ),
          SizedBox(width: context.wp(2.8)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: TextStyle(
                    fontSize: context.sp(13.5),
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                if (step.displayDateTime != null) ...[
                  SizedBox(height: context.hp(0.25)),
                  Text(
                    step.displayDateTime!,
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w600,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final TrackingTimelineModel step;
  final bool isLast;
  final bool isActive;
  final bool nextCompleted;

  const _TimelineRow({
    required this.step,
    required this.isLast,
    required this.isActive,
    required this.nextCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final bool done = step.isCompleted;
    final bool cancelled = _isCancelledStep(step);
    final double dot = context.wp(6.2);
    final double rail = context.wp(7.5);

    final Color trackColor = cancelled
        ? theme.error
        : done
        ? theme.success
        : theme.border;

    final bool lineFilled = done && nextCompleted && !_isCancelledStep(step);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: rail,
            child: Column(
              children: [
                Container(
                  width: dot,
                  height: dot,
                  decoration: BoxDecoration(
                    color: done ? trackColor : theme.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done || isActive
                          ? (cancelled
                                ? theme.error
                                : isActive && !done
                                ? theme.navy
                                : theme.success)
                          : theme.border,
                      width: 2,
                    ),
                    boxShadow: done
                        ? [
                            BoxShadow(
                              color: trackColor.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: done
                      ? Icon(
                          cancelled ? Icons.close_rounded : Icons.check_rounded,
                          size: context.sp(12),
                          color: Colors.white,
                        )
                      : isActive
                      ? Center(
                          child: Container(
                            width: context.wp(2),
                            height: context.wp(2),
                            decoration: BoxDecoration(
                              color: theme.navy,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: EdgeInsets.symmetric(vertical: context.hp(0.35)),
                      color: lineFilled
                          ? theme.success.withValues(alpha: 0.85)
                          : theme.border.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? context.hp(0.8) : context.hp(2.4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stepTitle(step),
                    style: TextStyle(
                      fontSize: context.sp(13.5),
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: cancelled
                          ? theme.error
                          : done || isActive
                          ? theme.textPrimary
                          : theme.textSecondary,
                    ),
                  ),
                  if (step.displayDateTime != null) ...[
                    SizedBox(height: context.hp(0.35)),
                    Text(
                      step.displayDateTime!,
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w600,
                        color: cancelled
                            ? theme.error.withValues(alpha: 0.85)
                            : const Color(0xFF878787),
                      ),
                    ),
                  ],
                  if (step.description.trim().isNotEmpty) ...[
                    SizedBox(height: context.hp(0.35)),
                    Text(
                      step.description,
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                        color: cancelled
                            ? theme.error.withValues(alpha: 0.75)
                            : theme.textSecondary.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CodPayableBar extends StatelessWidget {
  final double? amount;
  final Widget child;

  const _CodPayableBar({required this.amount, required this.child});

  @override
  Widget build(BuildContext context) {
    final payable = amount;
    if (payable == null) return child;

    final theme = context.appTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              'Payable Amount',
              style: TextStyle(
                fontSize: context.sp(12),
                fontWeight: FontWeight.w600,
                color: theme.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '₹${payable.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: context.hp(1)),
        child,
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  final Widget child;
  const _BottomBar({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.4),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _PressableButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final Color? color;
  final VoidCallback? onTap;

  const _PressableButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final bg = filled ? (color ?? theme.black) : theme.white;
    final fg = filled ? Colors.white : theme.textPrimary;

    return _PressableScale(
      onTap: onTap,
      child: Container(
        height: context.hp(6.2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(context.radius(40)),
          border: filled ? null : Border.all(color: theme.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fg, size: context.sp(19)),
            SizedBox(width: context.wp(2)),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: context.sp(15),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
  color: context.appTheme.white,
  borderRadius: BorderRadius.circular(context.radius(26)),
  border: Border.all(color: context.appTheme.border, width: 0.6),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ],
);

class _PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _PressableScale({required this.child, required this.onTap});

  @override
  State<_PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<_PressableScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: enabled
          ? () {
              HapticFeedback.lightImpact();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: enabled
            ? widget.child
            : Opacity(opacity: 0.5, child: widget.child),
      ),
    );
  }
}

class _PulseRing extends StatefulWidget {
  final double size;
  final Color color;
  const _PulseRing({required this.size, required this.color});

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final t = Curves.easeOut.transform(_c.value);
            final s = widget.size * (0.9 + 0.5 * t);

            return Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: 0.28 * (1 - t)),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TrackingSkeleton extends StatefulWidget {
  const _TrackingSkeleton();

  @override
  State<_TrackingSkeleton> createState() => _TrackingSkeletonState();
}

class _TrackingSkeletonState extends State<_TrackingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _box(double h) => Container(
    height: h,
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(context.wp(4)),
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, child) => ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment(-1.5 + 3 * _c.value, 0),
                end: Alignment(-0.5 + 3 * _c.value, 0),
                colors: [
                  Colors.grey.shade200,
                  Colors.grey.shade100,
                  Colors.grey.shade200,
                ],
              ).createShader(rect),
              child: child,
            ),
            child: Column(
              children: [
                _box(context.hp(36)),
                SizedBox(height: context.hp(2)),
                _box(context.hp(7)),
                SizedBox(height: context.hp(2)),
                _box(context.hp(18)),
                SizedBox(height: context.hp(2)),
                _box(context.hp(24)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapUnavailableCard extends StatelessWidget {
  const _MapUnavailableCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      height: context.hp(28),
      padding: EdgeInsets.all(context.wp(5)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(24)),
        border: Border.all(color: theme.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map_outlined,
            size: context.sp(36),
            color: theme.textSecondary,
          ),
          SizedBox(height: context.hp(1.2)),
          Text(
            'Map unavailable',
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(0.6)),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(12),
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
