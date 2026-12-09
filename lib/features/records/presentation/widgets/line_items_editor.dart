import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_icon_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_field.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:findo_erp/features/records/domain/line_item.dart';
import 'package:findo_erp/features/records/presentation/widgets/money_field.dart';
import 'package:flutter/material.dart';

class LineItemsEditor extends StatelessWidget {
  const LineItemsEditor({super.key, required this.items, this.onChanged});

  final List<LineItem> items;
  final ValueChanged<List<LineItem>>? onChanged;

  @override
  Widget build(BuildContext context) {
    final total = items.fold<num>(0, (sum, item) => sum + item.total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        SectionHeader(title: context.tr('common.record_line_items')),
        for (final (index, item) in items.indexed)
          _LineRow(
            key: ValueKey(index),
            item: item,
            onChanged: onChanged == null
                ? null
                : (value) {
                    final next = [...items];
                    next[index] = value;
                    onChanged!(next);
                  },
            onRemove: onChanged == null
                ? null
                : () {
                    final next = [...items]..removeAt(index);
                    onChanged!(next);
                  },
          ),
        if (onChanged != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: context.tr('common.record_add_line'),
              leadingIcon: AppIcons.add,
              size: AppButtonSize.small,
              onPressed: () => onChanged!([...items, const LineItem()]),
            ),
          ),
        Text(
          context.tr(
            'common.record_total',
            args: [
              AppFormat.money(
                total,
                symbol: context.tr('common.currency_symbol'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LineRow extends StatefulWidget {
  const _LineRow({
    super.key,
    required this.item,
    this.onChanged,
    this.onRemove,
  });

  final LineItem item;
  final ValueChanged<LineItem>? onChanged;
  final VoidCallback? onRemove;

  @override
  State<_LineRow> createState() => _LineRowState();
}

class _LineRowState extends State<_LineRow> {
  late final _name = TextEditingController(text: widget.item.name);
  late final _qty = TextEditingController(text: widget.item.qty.toString());
  late final _price = TextEditingController(text: widget.item.price.toString());

  @override
  void didUpdateWidget(covariant _LineRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.name != oldWidget.item.name &&
        _name.text != widget.item.name) {
      _name.text = widget.item.name;
    }
    if (widget.item.qty != oldWidget.item.qty &&
        MoneyField.parse(_qty.text) != widget.item.qty) {
      _qty.text = widget.item.qty.toString();
    }
    if (widget.item.price != oldWidget.item.price &&
        MoneyField.parse(_price.text) != widget.item.price) {
      _price.text = widget.item.price.toString();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final item = widget.item;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          AppTextField(
            label: context.tr('common.record_line_name'),
            controller: _name,
            enabled: enabled,
            onChanged: (name) =>
                widget.onChanged?.call(item.copyWith(name: name)),
          ),
          AppTextField(
            label: context.tr('common.record_quantity'),
            controller: _qty,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (text) => widget.onChanged?.call(
              item.copyWith(qty: MoneyField.parse(text) ?? 0),
            ),
          ),
          MoneyField(
            label: context.tr('common.record_price'),
            controller: _price,
            enabled: enabled,
            onChanged: (price) =>
                widget.onChanged?.call(item.copyWith(price: price ?? 0)),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                context.tr(
                  'common.record_subtotal',
                  args: [
                    AppFormat.money(
                      item.total,
                      symbol: context.tr('common.currency_symbol'),
                    ),
                  ],
                ),
              ),
              if (widget.onRemove != null)
                AppIconButton(
                  icon: AppIcons.delete,
                  tooltip: context.tr('common.delete'),
                  onPressed: widget.onRemove,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
