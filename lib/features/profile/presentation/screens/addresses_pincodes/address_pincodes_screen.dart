import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/address_card.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/edit_address_bottomsheet.dart';

class AddressPincodesScreen extends StatelessWidget {
  const AddressPincodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressBloc(sl<AddressRepository>())
        ..add(const AddressInitialLoaded())
        ..add(LoadSiteNames()),
      child: const _AddressPincodesView(),
    );
  }
}

class _AddressPincodesView extends StatefulWidget {
  const _AddressPincodesView();

  @override
  State<_AddressPincodesView> createState() => _AddressPincodesViewState();
}

class _AddressPincodesViewState extends State<_AddressPincodesView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<AddressBloc>();
      final state = bloc.state;

      if (!state.loading && !state.isPaginationLoading && state.hasMore) {
        bloc.add(const AddressesLoadMore());
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _openAddAddress(BuildContext context) async {
    final result = await context.push(AppRoutes.addAddressName);

    if (result == true && context.mounted) {
      context.read<AddressBloc>().add(const AddressInitialLoaded());
    }
  }

  // ---------------------------------------------------------------------------
  // Add address tile
  // ---------------------------------------------------------------------------
  Widget _addAddressTile(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.radius(16)),
        boxShadow: [
          BoxShadow(
            color: theme.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: theme.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radius(16)),
          side: BorderSide(color: theme.navy.withValues(alpha: 0.35)),
        ),
        child: InkWell(
          onTap: () => _openAddAddress(context),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(1.6),
            ),
            child: Row(
              children: [
                Container(
                  width: context.wp(11),
                  height: context.wp(11),
                  decoration: BoxDecoration(
                    color: theme.navy.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                  child: Icon(
                    Icons.add_location_alt_rounded,
                    color: theme.navy,
                    size: context.sp(22),
                  ),
                ),
                SizedBox(width: context.wp(3.5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Add new address",
                        style: TextStyle(
                          fontSize: context.sp(15),
                          fontWeight: FontWeight.w700,
                          color: theme.navy,
                        ),
                      ),
                      SizedBox(height: context.hp(0.3)),
                      Text(
                        "Save a new delivery location",
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: context.sp(24),
                  color: theme.icon,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section header
  // ---------------------------------------------------------------------------
  Widget _sectionHeader(BuildContext context, int count) {
    final theme = context.appTheme;

    return Row(
      children: [
        Container(
          width: 4,
          height: context.sp(16),
          decoration: BoxDecoration(
            color: theme.navy,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: context.wp(2)),
        Text(
          "Saved addresses",
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        if (count > 0) ...[
          SizedBox(width: context.wp(2)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(2.4),
              vertical: context.hp(0.3),
            ),
            decoration: BoxDecoration(
              color: theme.navy.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(context.radius(20)),
            ),
            child: Text(
              "$count",
              style: TextStyle(
                fontSize: context.sp(11.5),
                fontWeight: FontWeight.w800,
                color: theme.navy,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------
  Widget _emptyView(BuildContext context) {
    final theme = context.appTheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: context.hp(3)),
          AppLottie(
            asset: AppLottieAssets.notFound,
            width: context.wp(55),
            height: context.wp(55),
          ),
          SizedBox(height: context.hp(1.5)),
          Text(
            "No saved addresses",
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(0.8)),
          Text(
            "Add your first address to get your\norders delivered without a hitch.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(13.5),
              height: 1.4,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddressBloc, AddressState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: const AppAppBar(title: "My Addresses"),
          body: state.loading
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.wp(4),
                      context.hp(1.5),
                      context.wp(4),
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _addAddressTile(context),
                        SizedBox(height: context.hp(2.6)),
                        _sectionHeader(context, state.addresses.length),
                        SizedBox(height: context.hp(1.4)),
                        Expanded(
                          child: state.addresses.isEmpty
                              ? _emptyView(context)
                              : RefreshIndicator(
                                  onRefresh: () async {
                                    context.read<AddressBloc>().add(
                                      const AddressInitialLoaded(),
                                    );
                                  },
                                  child: ListView.separated(
                                    controller: _scrollController,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(
                                          parent: BouncingScrollPhysics(),
                                        ),
                                    padding: EdgeInsets.only(
                                      bottom: context.hp(3),
                                    ),
                                    itemCount:
                                        state.addresses.length +
                                        (state.isPaginationLoading ? 1 : 0),
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: context.hp(1.4)),
                                    itemBuilder: (context, index) {
                                      // Pagination loader at the bottom
                                      if (index >= state.addresses.length) {
                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: context.hp(1.5),
                                          ),
                                          child: const Center(
                                            child: SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                              ),
                                            ),
                                          ),
                                        );
                                      }

                                      final address = state.addresses[index];

                                      return addressCard(
                                        context,
                                        address,
                                        onDefaultTap: () {
                                          context.read<AddressBloc>().add(
                                            SetDefaultAddress(
                                              id: address.addressId,
                                            ),
                                          );
                                        },
                                        onEdit: () {
                                          showEditAddressBottomSheet(
                                            context,
                                            fullName: address.fullName,
                                            mobileNo: address.mobileNo,
                                            alternateMobileNo:
                                                address.alternateMobileNo,
                                            address: address.address,
                                            landmark: address.landmark,
                                            city: address.city,
                                            state: address.state,
                                            pinCode: address.pinCode.toString(),
                                            addressType: address.addressType,
                                            siteId: address.siteId,
                                            siteName: address.siteName,
                                            sites: state.sites,
                                            onUpdate:
                                                ({
                                                  required fullName,
                                                  required mobileNo,
                                                  required alternateMobileNo,
                                                  required address,
                                                  required landmark,
                                                  required city,
                                                  required stateName,
                                                  required pinCode,
                                                  required addressType,
                                                  String? siteId,
                                                }) async {
                                                  context
                                                      .read<AddressBloc>()
                                                      .add(
                                                        UpdateAddressEvent(
                                                          addressId: state
                                                              .addresses[index]
                                                              .addressId,
                                                          siteId: siteId,
                                                          fullName: fullName,
                                                          mobileNo: mobileNo,
                                                          alternateMobileNo:
                                                              alternateMobileNo,
                                                          address: address,
                                                          landmark: landmark,
                                                          city: city,
                                                          state: stateName,
                                                          pinCode: pinCode,
                                                          addressType:
                                                              addressType,
                                                        ),
                                                      );
                                                },
                                          );
                                        },
                                        onDelete: () {
                                          context.read<AddressBloc>().add(
                                            DeleteAddress(address.addressId),
                                          );
                                        },
                                      );
                                    },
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
