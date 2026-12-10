import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_list_tile.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_area.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_field.dart';
import 'package:findo_erp/core/design_system/widgets/app_toast.dart';
import 'package:findo_erp/core/design_system/widgets/confirm_dialog.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/field_def.dart';
import 'package:findo_erp/features/records/domain/line_item.dart';
import 'package:findo_erp/features/records/domain/record_attachment.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_form_cubit.dart';
import 'package:findo_erp/features/records/presentation/widgets/attachment_picker.dart';
import 'package:findo_erp/features/records/presentation/widgets/date_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/line_items_editor.dart';
import 'package:findo_erp/features/records/presentation/widgets/money_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/percent_slider.dart';
import 'package:findo_erp/features/records/presentation/widgets/relation_picker.dart';
import 'package:findo_erp/features/records/presentation/widgets/time_field.dart';
import 'package:findo_erp/features/records/presentation/widgets/warning_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _formSections = <({String titleKey, Set<FieldType> types})>[
  (
    titleKey: 'common.form_section_details',
    types: {FieldType.text, FieldType.email, FieldType.phone, FieldType.link},
  ),
  (
    titleKey: 'common.form_section_classification',
    types: {FieldType.enumChoice, FieldType.relation},
  ),
  (
    titleKey: 'common.form_section_schedule',
    types: {
      FieldType.number,
      FieldType.money,
      FieldType.percent,
      FieldType.date,
      FieldType.time,
    },
  ),
  (titleKey: 'common.form_section_notes', types: {FieldType.longText}),
];

class RecordFormView extends StatefulWidget {
  const RecordFormView({
    super.key,
    required this.config,
    required this.today,
    this.onSaved,
    this.onClose,
  });

  final EntityConfig config;
  final DateTime today;
  final ValueChanged<String>? onSaved;
  final VoidCallback? onClose;

  @override
  State<RecordFormView> createState() => _RecordFormViewState();
}

class _RecordFormViewState extends State<RecordFormView> {
  final _controllers = <String, TextEditingController>{};
  String? _handledSaved;
  bool _leaving = false;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RecordFormCubit, RecordFormState>(
      listener: (context, state) {
        final savedId = state.savedId;
        if (savedId == null || savedId == _handledSaved) return;
        _handledSaved = savedId;
        showAppToast(context, context.tr('common.form_saved'));
        widget.onSaved?.call(savedId);
      },
      builder: (context, state) {
        final cubit = context.read<RecordFormCubit>();
        if (state.status == LoadStatus.loading) {
          return const Padding(
            padding: EdgeInsetsDirectional.all(AppSpacing.lg),
            child: SkeletonList(),
          );
        }
        if (state.status == LoadStatus.failure) {
          return Center(
            child: ErrorState(
              title: context.tr(
                state.failure?.messageKey ?? 'common.error_generic',
              ),
              onAction: cubit.load,
            ),
          );
        }
        return PopScope(
          canPop: _leaving || !state.dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || _leaving) return;
            unawaited(_requestLeave());
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _body(context, cubit, state)),
              _saveBar(context, cubit, state),
            ],
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    RecordFormCubit cubit,
    RecordFormState state,
  ) {
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      children: [
        if (state.conflict) ...[
          WarningBanner(message: context.tr('common.form_conflict_message')),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: context.tr('common.form_reload_reapply'),
              tone: AppButtonTone.ghost,
              size: AppButtonSize.small,
              onPressed: () => unawaited(cubit.reloadAndReapply()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ] else if (state.saveFailure case final Failure failure) ...[
          WarningBanner(message: context.tr(failure.messageKey)),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final (titleKey, fields) in _groups(widget.config)) ...[
          SectionHeader(title: context.tr(titleKey)),
          const SizedBox(height: AppSpacing.xs),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (final field in fields)
                  _field(context, cubit, state, field),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        for (final field in widget.config.fields.where(
          (field) => field.type == FieldType.file,
        )) ...[
          SectionHeader(title: context.tr(field.labelKey(widget.config.key))),
          const SizedBox(height: AppSpacing.xs),
          GlassCard(
            child: _withError(
              context,
              state,
              field,
              AttachmentPicker(
                value: RecordAttachment.fromValue(state.values[field.key]),
                onChanged: (file) => cubit.setValue(field.key, file?.toJson()),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        for (final field in widget.config.fields.where(
          (field) => field.type == FieldType.lineItems,
        )) ...[
          _withError(
            context,
            state,
            field,
            LineItemsEditor(
              items: _lineItems(state.values[field.key]),
              onChanged: (items) => cubit.setValue(field.key, [
                for (final item in items) item.toJson(),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }

  Widget _saveBar(
    BuildContext context,
    RecordFormCubit cubit,
    RecordFormState state,
  ) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: GlassCard(
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              Expanded(
                child: AppButton(
                  label: context.tr('common.cancel'),
                  tone: AppButtonTone.ghost,
                  onPressed: state.submitting ? null : _requestLeave,
                ),
              ),
              Expanded(
                child: AppButton(
                  label: context.tr('common.save'),
                  leadingIcon: AppIcons.check,
                  isLoading: state.submitting,
                  onPressed: state.conflict
                      ? null
                      : () => unawaited(cubit.submit()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    BuildContext context,
    RecordFormCubit cubit,
    RecordFormState state,
    FieldDef field,
  ) {
    final label = context.tr(field.labelKey(widget.config.key));
    final error = state.errors[field.key];
    final errorText = error == null ? null : context.tr(error);
    switch (field.type) {
      case FieldType.text:
      case FieldType.email:
      case FieldType.phone:
      case FieldType.link:
        return AppTextField(
          label: label,
          controller: _controllerFor(field),
          errorText: errorText,
          keyboardType: switch (field.type) {
            FieldType.email => TextInputType.emailAddress,
            FieldType.phone => TextInputType.phone,
            FieldType.link => TextInputType.url,
            _ => TextInputType.text,
          },
          textInputAction: TextInputAction.next,
          onChanged: (value) => cubit.setValue(field.key, value),
        );
      case FieldType.longText:
        return AppTextArea(
          label: label,
          controller: _controllerFor(field),
          errorText: errorText,
          onChanged: (value) => cubit.setValue(field.key, value),
        );
      case FieldType.number:
        return AppTextField(
          label: label,
          controller: _controllerFor(field),
          errorText: errorText,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => cubit.setValue(
            field.key,
            value.trim().isEmpty ? null : num.tryParse(value.trim()),
          ),
        );
      case FieldType.money:
        return MoneyField(
          label: label,
          controller: _controllerFor(field),
          errorText: errorText,
          onChanged: (value) => cubit.setValue(field.key, value),
        );
      case FieldType.percent:
        return _withError(
          context,
          state,
          field,
          PercentSlider(
            label: label,
            value: _percent(state.values[field.key]),
            onChanged: (value) => cubit.setValue(field.key, value.round()),
          ),
        );
      case FieldType.date:
        return _withError(
          context,
          state,
          field,
          DateField(
            label: label,
            today: widget.today,
            value: _date(state.values[field.key]),
            onChanged: (value) => cubit.setValue(field.key, _formatDate(value)),
          ),
        );
      case FieldType.time:
        return _withError(
          context,
          state,
          field,
          TimeField(
            label: label,
            value: _time(state.values[field.key]),
            onChanged: (value) =>
                cubit.setValue(field.key, TimeField.format(value)),
          ),
        );
      case FieldType.enumChoice:
        return _withError(
          context,
          state,
          field,
          _enumTile(context, cubit, state, field, label),
        );
      case FieldType.relation:
        return _withError(
          context,
          state,
          field,
          RelationPicker(
            repository: cubit.repository,
            entityKey: field.entityKey!,
            label: label,
            selected: state.relationRef(field),
            onChanged: (ref) => cubit.selectRelation(field, ref),
          ),
        );
      case FieldType.file:
      case FieldType.lineItems:
        return const SizedBox.shrink();
    }
  }

  Widget _enumTile(
    BuildContext context,
    RecordFormCubit cubit,
    RecordFormState state,
    FieldDef field,
    String label,
  ) {
    final selected = switch (state.values[field.key]) {
      final int value => value,
      final num value => value.toInt(),
      _ => null,
    };
    final choice = field.choices.where((choice) => choice.value == selected);
    return AppListTile(
      title: label,
      subtitle: choice.isEmpty
          ? context.tr('common.record_choose')
          : _choiceLabel(context, field, choice.first),
      trailingIcon: AppIcons.expand,
      onTap: () async {
        final value = await showAppBottomSheet<int>(
          context,
          builder: (sheetContext) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              SectionHeader(title: label),
              for (final option in field.choices)
                AppListTile(
                  title: _choiceLabel(context, field, option),
                  trailingIcon: option.value == selected
                      ? AppIcons.check
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(option.value),
                ),
            ],
          ),
        );
        if (value != null && mounted) cubit.setValue(field.key, value);
      },
    );
  }

  Widget _withError(
    BuildContext context,
    RecordFormState state,
    FieldDef field,
    Widget child,
  ) {
    final key = state.errors[field.key];
    if (key == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxs,
      children: [
        child,
        Text(
          context.tr(key),
          style: context.texts.bodySmall?.copyWith(color: AppColors.bad),
        ),
      ],
    );
  }

  TextEditingController _controllerFor(FieldDef field) {
    return _controllers.putIfAbsent(field.key, () {
      final value = context.read<RecordFormCubit>().state.values[field.key];
      return TextEditingController(
        text: switch (field.type) {
          FieldType.number || FieldType.money => _rawNumber(value),
          _ => value is String ? value : '',
        },
      );
    });
  }

  Future<void> _requestLeave() async {
    final cubit = context.read<RecordFormCubit>();
    if (!cubit.state.dirty) {
      widget.onClose?.call();
      return;
    }
    final leave = await showConfirmDialog(
      context,
      title: context.tr('common.form_unsaved_title'),
      message: context.tr('common.form_unsaved_message'),
      confirmLabel: context.tr('common.form_discard'),
      danger: true,
    );
    if (!leave || !mounted) return;
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onClose?.call();
    });
  }

  List<(String, List<FieldDef>)> _groups(EntityConfig config) {
    final groups = <(String, List<FieldDef>)>[];
    for (final section in _formSections) {
      final fields = [
        for (final field in config.fields)
          if (section.types.contains(field.type)) field,
      ];
      if (fields.isNotEmpty) groups.add((section.titleKey, fields));
    }
    return groups;
  }

  String _choiceLabel(
    BuildContext context,
    FieldDef field,
    FieldChoice choice,
  ) {
    final key = field.choiceKey(widget.config.key, choice.value);
    final translated = context.tr(key);
    if (translated != key) return translated;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return isArabic ? choice.labelAr : choice.labelEn;
  }

  List<LineItem> _lineItems(Object? value) {
    if (value is! List) return const [];
    return [
      for (final entry in value)
        if (entry is Map<String, Object?>) LineItem.fromJson(entry),
    ];
  }

  double _percent(Object? value) {
    final number = switch (value) {
      final num value => value.toDouble(),
      final String value => double.tryParse(value) ?? 0,
      _ => 0.0,
    };
    return number.clamp(0, 100).toDouble();
  }

  DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  TimeOfDay? _time(Object? value) {
    if (value is! String) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  static String _formatDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '${value.year.toString().padLeft(4, '0')}-$month-$day';
  }

  static String _rawNumber(Object? value) => switch (value) {
    final num number when number % 1 == 0 => number.toInt().toString(),
    final num number => number.toString(),
    final String text => text,
    _ => '',
  };
}
