import 'package:dalleni/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../core/theme/dalleni_theme.dart';
import 'common_action.dart';

class AnswerActionsBar extends StatelessWidget {
  const AnswerActionsBar({
    super.key,
    required this.timestamp,
    required this.isUpvoted,
    required this.isDownvoted,
    required this.isMarkedSuccess,
    required this.isMarkedUnsuccess,
    required this.isApproved,
    required this.isQuestionOwner,
    this.onUpvote,
    this.onDownvote,
    this.onDelete,
    this.onToggleAccept,
    this.onToggleMarkSuccess,
    this.onToggleMarkUnsuccess,
    required this.isAnswerOwner,
  });

  final DateTime timestamp;
  final bool isUpvoted;
  final bool isDownvoted;
  final bool isMarkedSuccess;
  final bool isMarkedUnsuccess;
  final bool isApproved;
  final bool isQuestionOwner;
  final bool isAnswerOwner;
  final VoidCallback? onUpvote;
  final VoidCallback? onDownvote;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleAccept;
  final VoidCallback? onToggleMarkSuccess;
  final VoidCallback? onToggleMarkUnsuccess;

  @override
  Widget build(BuildContext context) {
    final colors = context.dalleniColors;

    return Wrap(
      spacing: 14,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          intl.DateFormat.MMMd().format(timestamp),
          style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
        ),
        CommentAction(
          label: context.l10n.translate('upvote'),
          isActive: isUpvoted,
          activeColor: colors.primary,
          onTap: onUpvote ?? () {},
        ),
        CommentAction(
          label: context.l10n.translate('downvote'),
          isActive: isDownvoted,
          activeColor: colors.error,
          onTap: onDownvote ?? () {},
        ),

        if (isAnswerOwner) ...[
          CommentAction(
            label: context.l10n.translate('delete'),
            isActive: false,
            activeColor: colors.error,
            onTap: onDelete ?? () {},
          ),
        ],

        if (isQuestionOwner) ...[
          CommentAction(
            label: context.l10n.translate(isApproved ? 'unaccept' : 'accept'),
            isActive: isApproved,
            activeColor: colors.secondary,
            onTap: onToggleAccept ?? () {},
          ),
        ] else ...[
          if (!isAnswerOwner) ...[
            CommentAction(
              label: context.l10n.translate('successful'),
              isActive: isMarkedSuccess,
              activeColor: colors.tertiary,
              onTap: onToggleMarkSuccess ?? () {},
            ),
            CommentAction(
              label: context.l10n.translate('unsuccessful'),
              isActive: isMarkedUnsuccess,
              activeColor: colors.error,
              onTap: onToggleMarkUnsuccess ?? () {},
            ),
          ],
        ],
        if (isApproved)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 15,
                color: colors.secondary,
              ),
              const SizedBox(width: 4),
              Text(
                context.l10n.translate('approved'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.secondary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
