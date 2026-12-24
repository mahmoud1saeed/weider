import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';
import 'package:weider/features/user/presentation/widgets/user_info_widgets/subscription_history.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/user_info_widgets/active_plan.dart';
import '../widgets/user_info_widgets/contact_info.dart';
import '../widgets/user_info_widgets/main_section.dart';

///* userModel is a model that i will modify it
class UserInfoScreen extends StatelessWidget {
  const UserInfoScreen({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<UserCubit, UserState, UserModel?>(
      selector: (state) => state.users[userId],
      builder: (context, userModel) {
        if (userModel == null) {
          return const Scaffold(body: Center(child: Text('User not found')));
        }
        return Scaffold(
          appBar: AppBar(
            ///*(text)
            centerTitle: false,
            title: Text(
              context.l10n.commandCenter,
              style: context.semiB20.copyWith(color: AppColors.white),
            ),
            actions: [
              if (userModel.endDate.expireDay > 3)
                EditUserInfoButton(userModel: userModel),
            ],
            actionsPadding: EdgeInsets.only(left: 10, right: 10),
          ),

          body: UserInfoBody(userModel: userModel),
        );
      },
    );
  }
}

class UserInfoBody extends StatelessWidget {
  const UserInfoBody({
    super.key,
    required this.userModel,
    this.padding = const EdgeInsets.all(16.0),
  });

  final UserModel userModel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: MainSection(user: userModel)),
          const SliverGap(16),
          if (userModel.phone != null)
            SliverToBoxAdapter(
              child: ContactSection(
                phoneNumber: userModel.phone!,
                name: userModel.name,
              ),
            ),
          const SliverGap(16),
          SliverToBoxAdapter(child: ActivePlan(user: userModel)),
          const SliverGap(16),
          if (userModel.note != null && userModel.note!.isNotEmpty)
            SliverToBoxAdapter(
              child: CustomContainerData(
                title: context.l10n.administrativeNotesSection,
                isSectionHeader: true,
                children: [
                  CustomContainerData(
                    title: context.l10n.notes,
                    isSectionHeader: false,
                    children: [
                      Text(
                        userModel.note!,
                        style: context.med14.withColor(AppColors.lightGray),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SliverGap(16),
          if (userModel.subscriptions != null &&
              userModel.subscriptions!.isNotEmpty)
            SliverToBoxAdapter(child: SubscriptionHistory(user: userModel)),
        ],
      ),
    );
  }
}

class EditUserInfoButton extends StatelessWidget {
  const EditUserInfoButton({
    super.key,
    required this.userModel,
    this.replaceRoute = true,
  });

  final UserModel userModel;
  final bool replaceRoute;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (replaceRoute) {
          Navigator.pushReplacementNamed(
            context,
            ScreensName.putUser,
            arguments: userModel,
          );
        } else {
          Navigator.pushNamed(
            context,
            ScreensName.putUser,
            arguments: userModel,
          );
        }
      },
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(CircleBorder()),
        backgroundColor: WidgetStatePropertyAll(AppColors.oliveOpacity30),
      ),
      icon: Icon(Icons.edit_outlined, color: AppColors.primary),
    );
  }
}

class CustomContainerData extends StatelessWidget {
  const CustomContainerData({
    super.key,
    required this.title,
    required this.children,
    required this.isSectionHeader,
  });
  final String title;
  final List<Widget> children;

  final bool isSectionHeader;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSectionHeader ? AppColors.surfaceLow : AppColors.surface,
        borderRadius: BorderRadius.circular(isSectionHeader ? 12 : 8),
        border: Border.all(width: 1, color: AppColors.surfaceBright),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: isSectionHeader
                ? context.semiB20.withColor(AppColors.white)
                : context.med14.withColor(AppColors.primaryLighter),
          ),
          ...children,
        ],
      ),
    );
  }
}
