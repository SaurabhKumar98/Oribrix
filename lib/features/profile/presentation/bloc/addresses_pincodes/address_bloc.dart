import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_state.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressRepository repository;

  AddressBloc(this.repository) : super(const AddressState()) {
    on<AddressInitialLoaded>(_onLoaded);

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
  }

  Future<void> _onLoaded(
    AddressInitialLoaded event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(loading: true));

    final addresses = await repository.getAddresses();

    emit(state.copyWith(loading: false, addresses: addresses));
  }

  void _onSetDefault(SetDefaultAddress event, Emitter<AddressState> emit) {
    final updated = List<AddressModel>.from(state.addresses);

    for (int i = 0; i < updated.length; i++) {
      updated[i] = AddressModel(
        type: updated[i].type,
        title: updated[i].title,
        address: updated[i].address,
        tag: updated[i].tag,
        isDefault: i == event.index,
      );
    }

    emit(state.copyWith(addresses: updated));
  }

  Future<void> _onSaveAddressPressed(
    SaveAddressPressed event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(loading: true));

    await Future.delayed(const Duration(milliseconds: 500));

    final updated = List<AddressModel>.from(state.addresses);

    updated.add(
      AddressModel(
        type: state.type,
        title: state.fullName,
        address:
            '${state.address}, ${state.city}, ${state.stateName} - ${state.pincode}',
        tag: state.landmark,
        isDefault: updated.isEmpty,
      ),
    );

    emit(state.copyWith(loading: false, success: true, addresses: updated));
  }
}
