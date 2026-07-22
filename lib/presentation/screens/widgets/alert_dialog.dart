import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bouncer_qr_app/data/data.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';

class AlertDialogBox extends StatelessWidget {
  const AlertDialogBox({
    super.key,
    this.title = 'Are you sure?',
    this.actionLabels,
    this.callbackActions,
    this.cancelLabel = LocalStorageKeys.cancel,
    this.onCancel,
    this.content,
    this.contentPadding,
    this.contentTextStyle,
  }) : assert(
         (actionLabels == null && callbackActions == null) ||
             (actionLabels != null &&
                 callbackActions != null &&
                 actionLabels.length == callbackActions.length),
         'Equal number of actionLabels & callbackActions must be passed',
       );

  final String title;
  final List<String>? actionLabels;
  final List<VoidCallback>? callbackActions;
  final String cancelLabel;
  final VoidCallback? onCancel;
  final Widget? content;
  final TextStyle? contentTextStyle;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) => (actionLabels?.length ?? 0) <= 1
      ? AlertDialog(
          actionsPadding: Dimens.edgeInsets16,
          title: Text(title),
          backgroundColor: AppColors.whiteColor,
          titleTextStyle: Styles.blackMedium12,
          contentPadding: contentPadding,
          contentTextStyle: contentTextStyle,
          content: content,
          actions: [
            TapHandler(
              onTap:
                  onCancel ??
                  () {
                    context.pop();
                  },
              child: Text(cancelLabel, style: Styles.blackSemiBold12),
            ),
            if (actionLabels != null) ...[
              Dimens.boxWidth6,
              TapHandler(
                onTap: () {
                  context.pop();
                  callbackActions!.first();
                },
                child: Text(actionLabels!.first, style: Styles.blackSemiBold12),
              ),
            ],
          ],
        )
      : SimpleDialog(
          title: Text(title, style: Styles.blackSemiBold12),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ...actionLabels!.map<Widget>((label) {
                  var action = callbackActions![actionLabels!.indexOf(label)];
                  return SimpleDialogOption(
                    child: TapHandler(
                      onTap: () {
                        context.pop();
                        action();
                      },
                      child: Text(label),
                    ),
                  );
                }).toList(),
                SimpleDialogOption(
                  child: TapHandler(onTap: onCancel, child: Text(cancelLabel)),
                ),
              ],
            ),
          ],
        );
}
