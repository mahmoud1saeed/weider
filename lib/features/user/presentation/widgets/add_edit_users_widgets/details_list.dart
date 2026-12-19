import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/core/theme/app_layout.dart';
import 'package:weider/features/user/data/models/user_form_dto.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/controllers/user_form_cubit/user_form_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/administrative_notes_section.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/personal_details_section.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/subscription_plan_section.dart';

class DetailsList extends StatefulWidget {
  const DetailsList({super.key, this.userModel, required this.formState});

  final UserModel? userModel;
  final GlobalKey<FormState> formState;

  @override
  State<DetailsList> createState() => _DetailsListState();
}

class _DetailsListState extends State<DetailsList> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _startDateController;
  late final TextEditingController _priceController;
  late final TextEditingController _notesController;

  bool _hideNotesField = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<UserFormCubit>().state;
    _nameController = TextEditingController(text: state.name ?? '');
    _phoneController = TextEditingController(text: state.phoneNumber ?? '');
    _startDateController = TextEditingController(
      text: state.startDate?.toFullYearMonthDay ?? '',
    );
    _priceController = TextEditingController(
      text: state.price?.toString() ?? '',
    );
    _notesController = TextEditingController(text: state.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _startDateController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text != value) {
      controller.text = value;
    }
  }

  Future<void> _pickStartDate() async {
    final currDate = DateTime.now();
    final initialDate =
        context.read<UserFormCubit>().state.startDate ?? currDate;
    final picked =
        await showDatePicker(
          context: context,
          firstDate: currDate.subtract(const Duration(days: 2 * 365)),
          lastDate: currDate.add(const Duration(days: 365)),
          initialDate: initialDate,
        ) ??
        initialDate;
    if (!mounted) return;
    context.read<UserFormCubit>().updateStartDate(picked);
  }

  void _toggleNotes() {
    setState(() {
      if (!_hideNotesField) {
        context.read<UserFormCubit>().updateNotes('');
        _notesController.clear();
      }
      _hideNotesField = !_hideNotesField;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isModify = widget.userModel == null;
    return MultiBlocListener(
      listeners: [
        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (prev, curr) => prev.name != curr.name,
          listener: (_, state) =>
              _syncController(_nameController, state.name ?? ''),
        ),
        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (prev, curr) => prev.phoneNumber != curr.phoneNumber,
          listener: (_, state) =>
              _syncController(_phoneController, state.phoneNumber ?? ''),
        ),
        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (prev, curr) => prev.startDate != curr.startDate,
          listener: (_, state) => _syncController(
            _startDateController,
            state.startDate?.toFullYearMonthDay ?? '',
          ),
        ),
        BlocListener<UserFormCubit, UserFormDto>(
          listenWhen: (prev, curr) => prev.notes != curr.notes,
          listener: (_, state) =>
              _syncController(_notesController, state.notes ?? ''),
        ),
      ],
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
        ),
        child: Form(
          key: widget.formState,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppLayout.xl,
            children: [
              PersonalDetailsSection(
                nameController: _nameController,
                phoneController: _phoneController,
                isModify: isModify,
              ),
              SubscriptionPlanSection(
                startDateController: _startDateController,
                priceController: _priceController,
                isModify: isModify,
                hideNotesField: _hideNotesField,
                onPickStartDate: _pickStartDate,
              ),
              AdministrativeNotesSection(
                notesController: _notesController,
                isModify: isModify,
                hideNotesField: _hideNotesField,
                onToggleNotes: _toggleNotes,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
