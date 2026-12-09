import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_area.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:findo_erp/features/records/domain/abilities.dart';
import 'package:findo_erp/features/records/domain/record_response.dart';
import 'package:flutter/material.dart';

class CommentsSection extends StatefulWidget {
  const CommentsSection({
    super.key,
    required this.comments,
    required this.abilities,
    this.refs = const {},
    this.onSubmit,
    this.onAdded,
  });

  final List<RecordComment> comments;
  final Abilities abilities;
  final RecordRefs refs;
  final Future<Result<RecordComment>> Function(String text)? onSubmit;
  final ValueChanged<RecordComment>? onAdded;

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final _composer = TextEditingController();
  final _posted = <RecordComment>[];
  String? _errorKey;
  bool _saving = false;

  @override
  void didUpdateWidget(covariant CommentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = widget.comments.map((comment) => comment.id).toSet();
    _posted.removeWhere((comment) => ids.contains(comment.id));
  }

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final submit = widget.onSubmit;
    if (submit == null || _saving || !widget.abilities.comment) return;
    final text = _composer.text.trim();
    if (text.isEmpty) {
      setState(() => _errorKey = 'common.required_field');
      return;
    }
    setState(() {
      _saving = true;
      _errorKey = null;
    });
    final reply = await submit(text);
    if (!mounted) return;
    switch (reply) {
      case Ok(:final value):
        _composer.clear();
        setState(() {
          _saving = false;
          _posted.add(value);
        });
        widget.onAdded?.call(value);
      case Err(:final failure):
        setState(() {
          _saving = false;
          _errorKey = failure.messageKey;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final comments = [...widget.comments, ..._posted];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        SectionHeader(title: context.tr('common.record_comments')),
        if (comments.isEmpty)
          Text(
            context.tr('common.record_no_comments'),
            style: context.texts.bodySmall,
          ),
        for (final comment in comments)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: [
                Text(
                  widget.refs['employees']?[comment.authorId]?.name ??
                      context.tr('common.record_author'),
                  style: context.texts.titleMedium,
                ),
                Text(comment.body),
                Text(
                  AppFormat.date(comment.createdAt),
                  style: context.texts.bodySmall,
                ),
              ],
            ),
          ),
        if (widget.abilities.comment && widget.onSubmit != null) ...[
          AppTextArea(
            label: context.tr('common.record_write_comment'),
            controller: _composer,
            enabled: !_saving,
            minLines: 2,
            maxLines: 4,
            errorText: _errorKey == null ? null : context.tr(_errorKey!),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: context.tr('common.record_send_comment'),
              onPressed: _send,
              isLoading: _saving,
            ),
          ),
        ],
      ],
    );
  }
}
