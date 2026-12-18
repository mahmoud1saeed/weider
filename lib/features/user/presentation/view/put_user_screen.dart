import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/user_body_inputs.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/uesr_image/user_image_cubit.dart';

///* userModel is a model that i will modify it
class PutUserScreen extends StatefulWidget {
  const PutUserScreen({super.key, this.userModel});
  final UserModel? userModel;

  @override
  State<PutUserScreen> createState() => _PutUserScreenState();
}

class _PutUserScreenState extends State<PutUserScreen> {
  String? imageName;

  late GlobalKey<FormState> formState;

  @override
  void initState() {
    super.initState();
    formState = GlobalKey();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UserImageCubit>(
      create: (context) => sl<UserImageCubit>(),

      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              ///*(text)
              centerTitle: false,
              title: Text(
                context.l10n.registerNewAthlete,
                style: context.semiB20.copyWith(color: AppColors.white),
              ),
              actionsPadding: EdgeInsets.only(left: 10, right: 10),
              actions: [
                BlocListener<UserImageCubit, String?>(
                  listener: (context, state) {
                    imageName = state;
                    log("image path listener $imageName");
                  },
                  child: ElevatedButton(
                    style: ButtonStyle(
                      foregroundColor: WidgetStatePropertyAll(
                        AppColors.primaryDark,
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(16),
                        ),
                      ),
                    ),

                    onPressed: () async {
                      saveUser(context);
                    },
                    child: Text(context.l10n.save),
                  ),
                ),
              ],
              shadowColor: AppColors.lightGray,
              elevation: .25,
              scrolledUnderElevation: 0,
            ),
            body: UserBodyInputs(
              userModel: widget.userModel,
              formState: formState,
            ),
          );
        },
      ),
    );
  }

  Future<void> saveUser(BuildContext context) async {
    if (!(formState.currentState?.validate() ?? false)) return;

    final collectedUser = context.read<UserFormCubit>().state;
    final userCubit = context.read<UserCubit>();
    final existingUser = widget.userModel;

    final UserModel user = existingUser != null
        ? existingUser.copyWith(
            name: collectedUser.name,
            startDate: collectedUser.startDate,
            phone: collectedUser.phoneNumber,
            price: collectedUser.price,
            note: collectedUser.notes,
            intervalTime: collectedUser.intervals,
            imageName: imageName,
          )
        : UserModel.create(
            name: collectedUser.name ?? '',
            startDate: collectedUser.startDate ?? DateTime.now(),
            phone: collectedUser.phoneNumber,
            price: collectedUser.price ?? 0.0,
            intervalTime: collectedUser.intervals ?? Intervals.month,
            imageName: imageName,
            note: collectedUser.notes,
          );

    final saved = await userCubit.putUser(newUser: user);
    if (!context.mounted) return;
    if (saved) {
      Navigator.maybePop(context);
      log("User : ${user.toString()} added");
    }
  }
}
