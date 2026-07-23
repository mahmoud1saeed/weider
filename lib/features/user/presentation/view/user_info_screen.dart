import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/widgets/user_info_widgets/subscription_history.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/user_info_widgets/active_plan.dart';
import '../widgets/user_info_widgets/contact_info.dart';
import '../widgets/user_info_widgets/main_section.dart';

///* userModel is a model that i will modify it
class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key, required this.userModel});
  final UserModel userModel;

  @override
  State<UserInfoScreen> createState() => _AddEditUserScreenState();
}

class _AddEditUserScreenState extends State<UserInfoScreen> {
  bool isChangable = false;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        ///*(text)
        centerTitle: false,
        title: Text(
          context.l10n.commandCenter,
          style: context.semiB20.copyWith(color: AppColors.white),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacementNamed(
                context,
                ScreensName.addEditUser,
                arguments: widget.userModel,
              );
            },
            style: ButtonStyle(
              shape: WidgetStatePropertyAll(CircleBorder()),
              backgroundColor: WidgetStatePropertyAll(AppColors.oliveOpacity30),
            ),
            icon: Icon(Icons.edit_outlined, color: AppColors.primary),
          ),
        ],
        actionsPadding: EdgeInsets.only(left: 10, right: 10),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: MainSection(user: widget.userModel)),
            SliverGap(16),
            if (widget.userModel.phone != null)
              SliverToBoxAdapter(
                child: ContactSection(
                  phoneNumber: widget.userModel.phone!,
                  name: widget.userModel.name,
                ),
              ),
            SliverGap(16),
            SliverToBoxAdapter(child: ActivePlan(user: widget.userModel)),
            SliverGap(16),
            if (widget.userModel.note != null &&
                widget.userModel.note!.isNotEmpty)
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
                          widget.userModel.note!,
                          style: context.med14.withColor(AppColors.lightGray),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            SliverGap(16),
            if (widget.userModel.subscriptions != null &&
                widget.userModel.subscriptions!.isNotEmpty)
              SliverToBoxAdapter(
                child: SubscriptionHistory(user: widget.userModel),
              ),
          ],
        ),
      ),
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
