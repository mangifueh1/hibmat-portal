import 'dart:async';

import 'package:flutter/material.dart';

bool showNetworkErrorDialogIfNeeded(BuildContext context, Object error) {
  if (!context.mounted || !_isNetworkError(error)) return false;

  final colors = Theme.of(context).colorScheme;
  unawaited(
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.wifi_off_rounded, color: colors.error),
        title: const Text('Connection problem'),
        content: const Text(
          'We couldn’t complete that request. Check your internet connection and try again.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    ).then<void>((_) {}),
  );
  return true;
}

bool _isNetworkError(Object error) {
  if (error is TimeoutException) return true;

  return switch (error.runtimeType.toString()) {
    'SocketException' ||
    '_ClientSocketException' ||
    'HttpException' ||
    'HandshakeException' ||
    'ClientException' ||
    'AuthRetryableFetchException' ||
    'FunctionsFetchException' ||
    'FetchException' => true,
    _ => false,
  };
}
