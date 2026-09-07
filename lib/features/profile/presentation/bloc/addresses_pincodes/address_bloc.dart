import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/utils/app_validator.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/geo_helper.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressRepository repository;

  AddressBloc(this.repository) : super(const AddressState()) {
    on<AddressInitialLoaded>(_onInitialLoaded);
    on<LoadSiteNames>(_onLoadSiteNames);

    on<SiteChanged>((event, emit) {
      emit(state.copyWith(selectedSite: event.site));
    });

    on<SetDefaultAddress>(_onSetDefault);

    on<FullNameChanged>((event, emit) {
      emit(state.copyWith(fullName: event.value));
    });

    on<MobileChanged>((event, emit) {
      emit(state.copyWith(mobile: event.value));
    });

    on<AddressChanged>((event, emit) {
      emit(state.copyWith(address: event.value));
    });

    on<LandmarkChanged>((event, emit) {
      emit(state.copyWith(landmark: event.value));
    });

    on<CityChanged>((event, emit) {
      emit(state.copyWith(city: event.value));
    });

    on<StateChanged>((event, emit) {
      emit(state.copyWith(stateName: event.value));
    });

    on<PincodeChanged>((event, emit) {
      emit(state.copyWith(pincode: event.value));
    });

    on<AddressTypeChanged>((event, emit) {
      emit(state.copyWith(type: event.value));
    });

    on<SaveAddressPressed>(_onSaveAddressPressed);

    on<UpdateAddressEvent>(_onUpdateAddress);
    on<DeleteAddress>(_onDeleteAddress);

    on<AddressesLoadMore>(_onLoadMore);
  }

  Future<void> _onInitialLoaded(
    AddressInitialLoaded event,
    Emitter<AddressState> emit,
  ) async {
    await _loadAddresses(emit, page: 1, isInitialLoad: true);
  }

  Future<void> _loadAddresses(
    Emitter<AddressState> emit, {
    required int page,
    required bool isInitialLoad,
  }) async {
    try {
      if (isInitialLoad) {
        emit(state.copyWith(loading: true, clearError: true));
      } else {
        emit(state.copyWith(isPaginationLoading: true, clearError: true));
      }

      final response = await repository.getAddresses(page: page);

      final newData = response.data.addresses;

      final pagination = response.data.pagination;

      final bool hasMore = pagination.page < pagination.totalPages;

      if (isInitialLoad) {
        emit(
          state.copyWith(
            loading: false,
            addresses: newData,
            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            clearError: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            loading: false,
            addresses: [...state.addresses, ...newData],
            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            clearError: true,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          isPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    AddressesLoadMore event,
    Emitter<AddressState> emit,
  ) async {
    if (state.isPaginationLoading || !state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    await _loadAddresses(emit, page: nextPage, isInitialLoad: false);
  }

  Future<void> _onLoadSiteNames(
    LoadSiteNames event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(siteLoading: true, loading: true, clearError: true));

    try {
      final sites = await repository.getSiteNames();

      emit(state.copyWith(siteLoading: false, loading: false, sites: sites));
    } catch (e) {
      emit(
        state.copyWith(
          siteLoading: false,
          loading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSetDefault(
    SetDefaultAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(loading: true, success: false, clearError: true));

    try {
      await repository.setDefaultAddress(addressId: event.id);

      await _loadAddresses(emit, page: 1, isInitialLoad: true);

      emit(state.copyWith(loading: false, success: true));
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          success: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSaveAddressPressed(
    SaveAddressPressed event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(loading: true, success: false, clearError: true));

    try {
      final latLng = await GeoCodingHelper.getLatLng(
        address: state.address,
        landmark: state.landmark,
        city: state.city,
        state: state.stateName,
        pinCode: state.pincode.toString(),
      );

      debugPrint("Latitude : ${latLng?.latitude}");
      debugPrint("Longitude: ${latLng?.longitude}");

      final mobileError = AppValidator.mobile(state.mobile);

      if (mobileError != null) {
        emit(
          state.copyWith(
            errorMessage: mobileError,
            success: false,
            loading: false,
          ),
        );
        return;
      }

      final pincodeError = AppValidator.pincode(state.pincode);

      if (pincodeError != null) {
        emit(
          state.copyWith(
            errorMessage: pincodeError,
            success: false,
            loading: false,
          ),
        );
        return;
      }

      final model = AddAddressModel(
        siteId: state.selectedSite?.id,
        mobileNo: state.mobile,
        address: state.address,
        landmark: state.landmark,
        city: state.city,
        state: state.stateName,
        pinCode: state.pincode,
        lattitude: latLng?.latitude ?? 0.0,
        longtitude: latLng?.longitude ?? 0.0,
        addressType: state.type,
      );

      await repository.saveAddress(model);

      await _loadAddresses(emit, page: 1, isInitialLoad: true);
      emit(state.copyWith(loading: false, success: true));
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          success: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateAddress(
    UpdateAddressEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(loading: true, success: false, clearError: true));

    try {
      final latLng = await GeoCodingHelper.getLatLng(
        address: event.address,
        landmark: event.landmark,
        city: event.city,
        state: event.state,
        pinCode: event.pinCode.toString(),
      );

      final pincodeError = AppValidator.pincode(event.pinCode);

      if (pincodeError != null) {
        emit(
          state.copyWith(
            loading: false,
            success: false,
            errorMessage: pincodeError,
          ),
        );
      }
      final model = AddAddressModel(
        siteId: event.siteId,
        mobileNo: event.mobileNo,
        address: event.address,
        landmark: event.landmark,
        city: event.city,
        state: event.state,
        pinCode: event.pinCode,
        lattitude: latLng?.latitude ?? 0.0,
        longtitude: latLng?.longitude ?? 0.0,
        addressType: event.addressType,
      );

      await repository.updateAddress(addressId: event.addressId, model: model);

      await _loadAddresses(emit, page: 1, isInitialLoad: true);
      emit(state.copyWith(loading: false, success: true));
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          success: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteAddress(
    DeleteAddress event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(loading: true, success: false, clearError: true));

    try {
      await repository.deleteAddress(addressId: event.addressId);

      await _loadAddresses(emit, page: 1, isInitialLoad: true);
      emit(state.copyWith(loading: false, success: true));
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          success: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
