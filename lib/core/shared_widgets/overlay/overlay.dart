import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';


part 'background.dart';
part 'success_dialog.dart';
part 'error_dialog.dart';
part 'action_dialog.dart';
part 'info_dialog.dart';

class AppUiOverlay {
  static OverlayEntry? _loadingIndicatorEntry;
  static final Map<String, OverlayEntry> _entries = {};

  showSuccessDialog(
    BuildContext context,
    String uniqueKey, {
    String? title,
    required String info,
    String? okayButtonText,
    Function? onPressedOkayButton,
  }) {
    if (_entries.containsKey(uniqueKey)) {
      throw "Duplicate success dialog key: $uniqueKey";
    }
    OverlayEntry? success;
    success = OverlayEntry(builder: (context) {
      return _OverlayBackground(
          absorbPointer: false,
          child: _OverlayDialogShape(
              child: _CustomSuccessDialog(
            info: info,
            okayButtonText: okayButtonText,
            onPressedOkayButton: () {
              _dismissDialog(uniqueKey);
              if (onPressedOkayButton != null) {
                onPressedOkayButton();
              }
            },
            title: title,
          )));
    });

    _entries[uniqueKey] = success;
    Overlay.of(context).insert(success);
  }

  showInfoDialog(
    BuildContext context,
    String uniqueKey, {
    required String title,
    required String info,
  }) {
    if (_entries.containsKey(uniqueKey)) {
      throw "Duplicate success dialog key: $uniqueKey";
    }
    OverlayEntry? success;
    success = OverlayEntry(builder: (context) {
      return _OverlayBackground(
          absorbPointer: false,
          close: () => _dismissDialog(uniqueKey),
          child: _OverlayDialogShape(
              child: _CustomInfoDialog(
            info: info,
            title: title,
          )));
    });

    _entries[uniqueKey] = success;
    Overlay.of(context).insert(success);
  }

  showActionDialog(
    BuildContext context,
    String uniqueKey, {
    required String title,
    required String info,
    String? okayButtonText,
    Function? onPressedOkayButton,
  }) {
    if (_entries.containsKey(uniqueKey)) {
      throw "Duplicate action dialog key: $uniqueKey";
    }
    OverlayEntry? success;
    success = OverlayEntry(builder: (context) {
      return _OverlayBackground(
          absorbPointer: false,
          child: _OverlayDialogShape(
              child: _CustomActionDialog(
            onPressedCancelButton: () => _dismissDialog(uniqueKey),
            info: info,
            okayButtonText: okayButtonText,
            onPressedOkayButton: () {
              _dismissDialog(uniqueKey);
              if (onPressedOkayButton != null) {
                onPressedOkayButton();
              }
            },
            title: title,
          )));
    });

    _entries[uniqueKey] = success;
    Overlay.of(context).insert(success);
  }

  _dismissDialog(String uniqueKey) {
    final entry = _entries[uniqueKey];
    if (entry != null) {
      entry.remove();
      _entries.remove(uniqueKey);
    }
  }

  Future<void> showErrorDialog(
    BuildContext context,
    String uniqueKey, {
    String? title,
    required String info,
    String? okayButtonText,
    Function()? onPressedOkayButton,
  }) async {
    var completer = Completer();
    if (_entries.containsKey(uniqueKey)) {
      throw "Duplicate error dialog key: $uniqueKey";
    }
    OverlayEntry? error;
    error = OverlayEntry(builder: (context) {
      return _OverlayBackground(
          absorbPointer: false,
          close: (){
            _dismissDialog(uniqueKey);
            completer.complete();
          },
          child: _OverlayDialogShape(
              child: _CustomErrorDialog(
            info: info,
            title: title,
            okayButtonText: okayButtonText,
            onPressedOkayButton: () {
              _dismissDialog(uniqueKey);
              if (onPressedOkayButton != null) {
                onPressedOkayButton()!;
              }
              completer.complete();
            },
          )));
    });

    _entries[uniqueKey] = error;
    Overlay.of(context).insert(error);
    return completer.future;
  }

  static showLoadingIndicator(context) {
    if (_loadingIndicatorEntry != null) {
      return;
    }
    _loadingIndicatorEntry = OverlayEntry(builder: (context) {
      return _OverlayBackground(
        absorbPointer: true,
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: KuduColors.surface,
            borderRadius: KuduRadii.circular(KuduRadii.xl),
            boxShadow: KuduShadows.elevated,
          ),
          alignment: Alignment.center,
          child: const KuduSpinner(size: 28, stroke: 3),
        ),
      );
    });
    Overlay.of(context, rootOverlay: true).insert(_loadingIndicatorEntry!);
  }

  static dismissLoadingIndicator() {
    if (_loadingIndicatorEntry == null) {
      return;
    }

    _loadingIndicatorEntry!.remove();
    _loadingIndicatorEntry = null;
  }

  // All toasts render through the single KuduToast design.
  showSuccessSnackbarMessage(BuildContext context, {required String message}) =>
      KuduToast.show(context, message, type: KuduToastType.success);

  showErrorSnackbarMessage(BuildContext context, {required String message}) =>
      KuduToast.show(context, message,
          type: KuduToastType.error,
          duration: const Duration(milliseconds: 4000));

  showInfoSnackbarMessage(BuildContext context, {required String message}) =>
      KuduToast.show(context, message, type: KuduToastType.info);
}
