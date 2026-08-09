import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/uesr_image/user_image_cubit.dart';

import 'details_list.dart';
import 'image_part/custom_image_selection.dart';

class UserBodyInputs extends StatelessWidget {
  const UserBodyInputs({
    super.key,
    this.userModel, required this.formState,

  });
  final UserModel? userModel;
  final GlobalKey<FormState> formState;

  @override
  Widget build(BuildContext context) {
    return UserBodyInputsPrepared(
      userModel: userModel,
      formState: formState,

    );
  }
}

class UserBodyInputsPrepared extends StatefulWidget {
  final GlobalKey<FormState> formState;

  const UserBodyInputsPrepared({
    super.key,
    this.userModel,
    required this.formState,

  });
  final UserModel? userModel;
  @override
  State<UserBodyInputsPrepared> createState() => _UserBodyInputsPreparedState();
}

class _UserBodyInputsPreparedState extends State<UserBodyInputsPrepared> {
  @override
  void initState() {
    super.initState();
    if (widget.userModel != null) {
      context.read<UserImageCubit>().storeImageName(
        imageName: widget.userModel!.imageName,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsetsGeometry.all(16),
        child: Column(
          spacing: 16,

          children: [
            BlocBuilder<UserImageCubit, String?>(
              builder: (context, state) {
                return CustomImageSelection(
                  imageName: state,
                  isActive: widget.userModel?.isActive ?? true,
                );
              },
            ),
            DetailsList(
              userModel: widget.userModel,
              formState: widget.formState,

            ),
          ],
        ),
      ),
    );
  }
}
