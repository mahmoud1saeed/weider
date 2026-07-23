// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:weider/core/constants/adapter_keys.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
part 'user_state_model.g.dart';

@HiveType(typeId: AdapterKeys.userStateModel)
class UserStateModel extends Equatable {
  @HiveField(0)
  final List<UserModel> active;

  @HiveField(1)
  final List<UserModel> deactive;
  const UserStateModel({this.active = const[], this.deactive = const[]});

  UserStateModel copyWith({
    List<UserModel>? active,
    List<UserModel>? deactive,
  }) {
    return UserStateModel(
      active: active ?? this.active,
      deactive: deactive ?? this.deactive,
    );
  }

  List<UserModel> allUsers() => List.from(active)..addAll(deactive);

  @override
  String toString() => 'UserStateModel(active: $active, deactive: $deactive)';
  
  @override
  List<Object?> get props => [active, deactive];

}
