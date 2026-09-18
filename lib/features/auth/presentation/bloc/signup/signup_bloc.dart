import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_event.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  SignupBloc(this.authRepository) : super(const SignupState()) {
    on<SignupFullNameChanged>(_onFullNameChanged);
    on<SignupPhoneChanged>(_onPhoneChanged);
    on<SignupEmailChanged>(_onEmailChanged);
    on<SignupPincodeChanged>(_onPincodeChanged);
    on<SignupTermsToggled>(_onTermsToggled);
    on<SignupProfileImageChanged>(_onProfileImageChanged);
    on<SignupReferralCodeChanged>(_onReferralCodeChanged);
    on<SignupSubmitted>(_onSignupSubmitted);
    on<SignupMessagesCleared>(_onMessagesCleared);
  }

  final AuthRepository authRepository;

  void _onFullNameChanged(
    SignupFullNameChanged event,
    Emitter<SignupState> emit,
  ) {
    final value = event.fullName;

    emit(state.copyWith(fullName: value, clearError: true));
  }

  void _onPhoneChanged(SignupPhoneChanged event, Emitter<SignupState> emit) {
    final phone = event.phone.replaceAll(RegExp(r'[^0-9]'), '');

    emit(state.copyWith(phone: phone, clearError: true, clearSuccess: true));
  }

  void _onEmailChanged(SignupEmailChanged event, Emitter<SignupState> emit) {
    emit(
      state.copyWith(
        email: event.email.trim(),
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  void _onPincodeChanged(
    SignupPincodeChanged event,
    Emitter<SignupState> emit,
  ) {
    final pincode = event.pincode.replaceAll(RegExp(r'[^0-9]'), '');

    emit(
      state.copyWith(pincode: pincode, clearError: true, clearSuccess: true),
    );
  }

  void _onTermsToggled(SignupTermsToggled event, Emitter<SignupState> emit) {
    emit(state.copyWith(acceptTerms: !state.acceptTerms, clearError: true));
  }

  void _onProfileImageChanged(
    SignupProfileImageChanged event,
    Emitter<SignupState> emit,
  ) {
    emit(
      state.copyWith(
        profileImage: event.image,
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  void _onReferralCodeChanged(
    SignupReferralCodeChanged event,
    Emitter<SignupState> emit,
  ) {
    emit(
      state.copyWith(
        referralCode: event.referralCode.trim(),
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  Future<void> _onSignupSubmitted(
    SignupSubmitted event,
    Emitter<SignupState> emit,
  ) async {
    if (state.isLoading) return;

    if (state.fullName.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Please enter your full name.'));
      return;
    }

    if (!state.isFullNameValid) {
      emit(
        state.copyWith(
          errorMessage: state.fullNameError ?? 'Enter a valid name.',
        ),
      );
      return;
    }

    if (state.phone.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Please enter your mobile number.'));
      return;
    }

    if (!state.isPhoneValid) {
      emit(state.copyWith(errorMessage: 'Enter a valid mobile number.'));
      return;
    }

    if (state.email.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Please enter your email address.'));
      return;
    }

    if (!state.isEmailValid) {
      emit(state.copyWith(errorMessage: 'Enter a valid email address.'));
      return;
    }

    if (state.pincode.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Please enter your pincode.'));
      return;
    }

    if (!state.isPincodeValid) {
      emit(state.copyWith(errorMessage: 'Enter a valid 6-digit pincode.'));
      return;
    }

    if (!state.acceptTerms) {
      emit(
        state.copyWith(
          errorMessage:
              'Please accept the Terms & Conditions and Privacy Policy.',
        ),
      );
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final result = await authRepository.signup(
        profileImage: state.profileImage,
        fullName: state.fullName.trim(),
        phone: state.phone.trim(),
        email: state.email.trim(),
        password: '',
        pincode: state.pincode.trim(),
        referralCode: state.referralCode.trim().isEmpty
            ? null
            : state.referralCode.trim(),
      );

      await AppPreferences.saveUserMobile(state.phone);

      emit(
        state.copyWith(
          isLoading: false,
          isSuccess: true,
          successMessage: result.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          isSuccess: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  void _onMessagesCleared(
    SignupMessagesCleared event,
    Emitter<SignupState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
