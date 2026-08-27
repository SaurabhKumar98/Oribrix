import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/utils/app_validator.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_event.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final AuthRepository authRepository;

  SignupBloc(this.authRepository) : super(const SignupState()) {
    on<SignupFullNameChanged>(_onFullNameChanged);

    on<SignupPhoneChanged>(_onPhoneChanged);

    on<SignupEmailChanged>(_onEmailChanged);

    on<SignupPasswordChanged>(_onPasswordChanged);

    on<SignupPincodeChanged>(_onPincodeChanged);

    on<SignupTermsToggled>(_onTermsToggled);

    on<SignupProfileImageChanged>(_onProfileImageChanged);

    on<SignupReferralCodeChanged>(_onReferralCodeChanged);

    on<SignupSubmitted>(_onSignupSubmitted);

    on<SignupMessagesCleared>(_onMessagesCleared);
  }

  void _onFullNameChanged(
    SignupFullNameChanged event,
    Emitter<SignupState> emit,
  ) {
    emit(
      state.copyWith(
        fullName: event.fullName,
        clearError: true,
        clearSuccess: true,
      ),
    );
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

  void _onPasswordChanged(
    SignupPasswordChanged event,
    Emitter<SignupState> emit,
  ) {
    emit(
      state.copyWith(
        password: event.password,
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

    // if (state.profileImage == null) {
    //   emit(state.copyWith(errorMessage: 'Please upload image.'));
    //   return;
    // }
    final fullNameError = AppValidator.fullName(state.fullName);

    if (fullNameError != null) {
      emit(state.copyWith(errorMessage: fullNameError));
      return;
    }

    final phoneError = AppValidator.mobile(state.phone);

    if (phoneError != null) {
      emit(state.copyWith(errorMessage: phoneError));
      return;
    }

    final emailError = AppValidator.email(state.email);

    if (emailError != null) {
      emit(state.copyWith(errorMessage: emailError));
      return;
    }

    final passwordError = AppValidator.password(state.password);

    if (passwordError != null) {
      emit(state.copyWith(errorMessage: passwordError));
      return;
    }

    final pincodeError = AppValidator.pincode(state.pincode);

    if (pincodeError != null) {
      emit(state.copyWith(errorMessage: pincodeError));
      return;
    }

    if (!state.acceptTerms) {
      emit(
        state.copyWith(errorMessage: 'Please accept Terms & Privacy Policy.'),
      );
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final result = await authRepository.signup(
        profileImage: state.profileImage,
        fullName: state.fullName,
        phone: state.phone,
        email: state.email,
        password: state.password,
        pincode: state.pincode,
        referralCode: state.referralCode,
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
