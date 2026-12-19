import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/user_form_dto.dart';
import 'package:weider/features/user/domain/services/payment_mode.dart';

class UserFormCubit extends Cubit<UserFormDto> {
  UserFormCubit(super.defaultUserInfoDto);

  void updateName(String name) => emit(state.copyWith(name: name));

  void updateStartDate(DateTime startDate) =>
      emit(state.copyWith(startDate: startDate));

  void updatePrice(double price) => emit(state.copyWith(price: price));

  void updateInterval(Intervals interval) =>
      emit(state.copyWith(intervals: interval));

  void updateNotes(String notes) => emit(state.copyWith(notes: notes));

  void updatePhoneNumber(String phoneNumber) =>
      emit(state.copyWith(phoneNumber: phoneNumber));

  void updatePaymentMode(PaymentMode mode) => emit(
    state.copyWith(
      paymentMode: mode,
      clearInitialAmountPaid: mode != PaymentMode.partial,
      clearPaymentDueDate: mode == PaymentMode.full,
    ),
  );

  void updateInitialAmountPaid(double? amount) => emit(
    amount == null
        ? state.copyWith(clearInitialAmountPaid: true)
        : state.copyWith(initialAmountPaid: amount),
  );

  void updatePaymentDueDate(DateTime? dueDate) => emit(
    dueDate == null
        ? state.copyWith(clearPaymentDueDate: true)
        : state.copyWith(paymentDueDate: dueDate),
  );
}
