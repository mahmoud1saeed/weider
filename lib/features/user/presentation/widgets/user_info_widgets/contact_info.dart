import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/features/user/domain/services/phone_call_service.dart';
import 'package:weider/features/user/domain/services/whatsapp_chat_service.dart';

import '../../../../../core/extension/text_style_on_context.dart';
import '../../../../../core/extension/with_color_on_text_style.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../view/user_info_screen.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({
    super.key,
    required this.phoneNumber,
    required this.name,
  });
  final String phoneNumber;
  final String name;

  @override
  Widget build(BuildContext context) {
    return CustomContainerData(
      isSectionHeader: true,
      title: context.l10n.contactInfo,
      children: [PhoneWithContacts(phoneNumber: phoneNumber, name: name)],
    );
  }
}

class PhoneWithContacts extends StatelessWidget {
  const PhoneWithContacts({
    super.key,
    required this.phoneNumber,
    required this.name,
  });
  final String phoneNumber;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.neutralBorder),
        color: AppColors.surface,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.phoneNumberLabel,
                style: context.med14.withColor(AppColors.primaryLighter),
              ),
              Text(phoneNumber, style: context.reg16.withColor(AppColors.white)),
            ],
          ),
          Row(
            spacing: 2,
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  makePhoneCall(phoneNumber);
                },

                padding: EdgeInsets.all(8),
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(CircleBorder()),
                  backgroundColor: WidgetStatePropertyAll(
                    AppColors.oliveOpacity30,
                  ),
                ),
                icon: Icon(Icons.call_outlined, color: AppColors.primary),
              ),
              IconButton(
                onPressed: () {
                  openWhatsApp(
                    phoneNumber: "+2$phoneNumber",
                    message: context.l10n.whatsappMessage(name),
                  );
                },
                padding: EdgeInsets.all(8),
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(CircleBorder()),
                  backgroundColor: WidgetStatePropertyAll(
                    AppColors.oliveOpacity30,
                  ),
                ),
                icon: Icon(Icons.message_outlined, color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
