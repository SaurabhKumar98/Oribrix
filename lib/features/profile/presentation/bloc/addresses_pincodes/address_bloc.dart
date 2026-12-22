import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/network/network_error_handler.dart';
import 'package:housizy/core/utils/app_validator.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';
import 'package:housizy/features/profile/presentation/widgets/addresses_pincodes/geo_helper.dart';

String _alternateError(String mobile, String alternate) {
  final error = const AddressState().validateField(
    field: 'alternateMobile',
    value: alternate,
  );
  if (error.isNotEmpty) return error;
  final primary = mobile.trim();
  final other = alternate.trim();
  if (other.isNotEmpty && other == primary) {
    return 'Use a different mobile number';
  }
  return '';
}

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressRepository repository;

  AddressBloc(this.repository) : super(const AddressState()) {
    on<AddressInitialLoaded>(_onInitialLoaded);
    on<LoadSiteNames>(_onLoadSiteNames);
    on<HomeAddressUpdated>(_onHomeAddressUpdated);
    on<HomeLiveLocationUpdated>(_onHomeLiveLocationUpdated);

    on<SiteChanged>((event, emit) {
      emit(
        state.copyWith(
          selectedSite: event.site,
          clearSelectedSite: event.site == null,
        ),
      );
    });

    on<SetDefaultAddress>(_onSetDefault);

    on<FullNameChanged>((event, emit) {
      final error = state.validateField(field: 'fullName', value: event.value);
      emit(state.copyWith(fullName: event.value, fullNameError: error));
    });

    on<MobileChanged>((event, emit) {
      final error = state.validateField(field: 'mobile', value: event.value);
      final alternateError = _alternateError(
        event.value,
        state.alternateMobile,
      );

      emit(
        state.copyWith(
          mobile: event.value,
          mobileError: error,
          alternateMobileError: alternateError,
        ),
      );
    });

    on<AlternateMobileChanged>((event, emit) {
      emit(
        state.copyWith(
          alternateMobile: event.value,
          alternateMobileError: _alternateError(state.mobile, event.value),
        ),
      );
    });

    on<HouseNumberChanged>((event, emit) {
      final error = state.validateField(
        field: 'houseNumber',
        value: event.value,
      );

      emit(state.copyWith(houseNumber: event.value, houseNumberError: error));
    });

    on<AddressChanged>((event, emit) {
      final error = state.validateField(field: 'address', value: event.value);

      emit(state.copyWith(address: event.value, addressError: error));
    });

    on<LandmarkChanged>((event, emit) {
      final error = state.validateField(field: 'landmark', value: event.value);

      emit(state.copyWith(landmark: event.value, landmarkError: error));
    });

    on<CityChanged>((event, emit) {
      final error = state.validateField(field: 'city', value: event.value);

      emit(state.copyWith(city: event.value, cityError: error));
    });

    on<StateChanged>((event, emit) {
      final error = state.validateField(field: 'state', value: event.value);

      emit(state.copyWith(stateName: event.value, stateError: error));
    });

    on<PincodeChanged>((event, emit) {
      final error = state.validateField(field: 'pincode', value: event.value);

      emit(state.copyWith(pincode: event.value, pincodeError: error));
    });

    on<AddressTypeChanged>((event, emit) {
      final error = state.validateField(field: 'type', value: event.value);

      emit(state.copyWith(type: event.value, typeError: error));
    });

    on<PrefillAddressFromLiveLocation>(_onPrefillFromLiveLocation);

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

  void _onPrefillFromLiveLocation(
    PrefillAddressFromLiveLocation event,
    Emitter<AddressState> emit,
  ) {
    emit(
      state.copyWith(
        // House / building stays empty for the user to fill.
        houseNumber: '',
        houseNumberError: '',
        address: event.address,
        addressError: state.validateField(
          field: 'address',
          value: event.address,
        ),
        landmark: event.landmark,
        landmarkError: state.validateField(
          field: 'landmark',
          value: event.landmark,
        ),
        city: event.city,
        cityError: state.validateField(field: 'city', value: event.city),
        stateName: event.state,
        stateError: state.validateField(field: 'state', value: event.state),
        pincode: event.pincode,
        pincodeError: state.validateField(
          field: 'pincode',
          value: event.pincode,
        ),
        latitude: event.latitude,
        longitude: event.longitude,
      ),
    );
  }

  Future<void> _onSaveAddressPressed(
    SaveAddressPressed event,
    Emitter<AddressState> emit,
  ) async {
    final fullNameError = state.validateField(
      field: 'fullName',
      value: state.fullName,
    );

    final mobileError = state.validateField(
      field: 'mobile',
      value: state.mobile,
    );

    final alternateMobileError = _alternateError(
      state.mobile,
      state.alternateMobile,
    );

    final houseNumberError = state.validateField(
      field: 'houseNumber',
      value: state.houseNumber,
    );

    final addressError = state.validateField(
      field: 'address',
      value: state.address,
    );

    final landmarkError = state.validateField(
      field: 'landmark',
      value: state.landmark,
    );

    final cityError = state.validateField(field: 'city', value: state.city);

    final stateError = state.validateField(
      field: 'state',
      value: state.stateName,
    );

    final pincodeError = state.validateField(
      field: 'pincode',
      value: state.pincode,
    );

    final typeError = state.validateField(field: 'type', value: state.type);

    emit(
      state.copyWith(
        fullNameError: fullNameError,
        mobileError: mobileError,
        alternateMobileError: alternateMobileError,
        houseNumberError: houseNumberError,
        addressError: addressError,
        landmarkError: landmarkError,
        cityError: cityError,
        stateError: stateError,
        pincodeError: pincodeError,
        typeError: typeError,
      ),
    );

    final hasValidationError =
        fullNameError.isNotEmpty ||
        mobileError.isNotEmpty ||
        alternateMobileError.isNotEmpty ||
        houseNumberError.isNotEmpty ||
        addressError.isNotEmpty ||
        landmarkError.isNotEmpty ||
        cityError.isNotEmpty ||
        stateError.isNotEmpty ||
        pincodeError.isNotEmpty ||
        typeError.isNotEmpty;

    if (hasValidationError) {
      return;
    }

    emit(state.copyWith(loading: true, success: false, clearError: true));

    try {
      final completeAddress =
          '${state.houseNumber.trim()}, ${state.address.trim()}';

      double latitude = state.latitude ?? 0.0;
      double longitude = state.longitude ?? 0.0;

      // Prefer GPS coords from live-location prefill; otherwise geocode.
      if (state.latitude == null || state.longitude == null) {
        final latLng = await GeoCodingHelper.getLatLng(
          address: completeAddress,
          landmark: state.landmark,
          city: state.city,
          state: state.stateName,
          pinCode: state.pincode,
        );
        latitude = latLng?.latitude ?? 0.0;
        longitude = latLng?.longitude ?? 0.0;
      }

      // Site is optional — omit unless user explicitly selected one.
      final selectedSiteId = state.selectedSite?.id.trim();
      final siteId = (selectedSiteId != null && selectedSiteId.isNotEmpty)
          ? selectedSiteId
          : null;

      final model = AddAddressModel(
        siteId: siteId,
        fullName: state.fullName.trim(),
        mobileNo: state.mobile.trim(),
        alternateMobileNo: state.alternateMobile.trim(),
        address: completeAddress,
        landmark: state.landmark,
        city: state.city,
        state: state.stateName,
        pinCode: state.pincode,
        lattitude: latitude,
        longtitude: longitude,
        addressType: state.type,
      );

      log('SAVE_ADDRESS body => ${model.toJson()}', name: 'ADD_ADDRESS');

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
      final updateSiteId = event.siteId?.trim();
      final model = AddAddressModel(
        siteId: (updateSiteId != null && updateSiteId.isNotEmpty)
            ? updateSiteId
            : null,
        clearSiteWhenEmpty: true,
        fullName: event.fullName,
        mobileNo: event.mobileNo,
        alternateMobileNo: event.alternateMobileNo,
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

  Future<void> _onHomeAddressUpdated(
    HomeAddressUpdated event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(isUpdatingAddress: true, clearError: true));

    try {
      await repository.updateHomeSelectedAddress(addressId: event.addressId);

      emit(state.copyWith(isUpdatingAddress: false, clearError: true));
    } catch (e) {
      emit(
        state.copyWith(
          isUpdatingAddress: false,
          errorMessage: NetworkErrorHandler.getUserFriendlyError(e.toString()),
        ),
      );
    }
  }

  Future<void> _onHomeLiveLocationUpdated(
    HomeLiveLocationUpdated event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(isLiveLocationUpdating: true, clearError: true));

    try {
      await repository.updateUserLiveLocation(
        lattitude: event.lattitude,
        longitude: event.longitude,
      );

      emit(state.copyWith(isLiveLocationUpdating: false, clearError: true));
    } catch (e) {
      emit(
        state.copyWith(
          isLiveLocationUpdating: false,
          errorMessage: NetworkErrorHandler.getUserFriendlyError(e.toString()),
        ),
      );
    }
  }
}
