// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/platform/qr_scanner.dart';
import 'package:tix_mobile/src/core/router/routes.dart';
import 'package:tix_mobile/src/features/connect/application/connect_flow.dart'
    show pairingFlowKey;
import 'package:tix_mobile/src/features/connect/application/pairing_flow.dart';

/// Connecting with a QR code from tix: the camera where there is one, a
/// pasted link everywhere, then a confirmation of the server and tenant
/// before the one-time code is redeemed.
class PairScreen extends ConsumerStatefulWidget {
  /// Scans, or confirms [link] when one came with a `tix://` link or share.
  const PairScreen({this.link = '', super.key});

  /// A pairing link to confirm straight away.
  final String link;

  @override
  ConsumerState<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends ConsumerState<PairScreen> {
  final _pasted = TextEditingController();

  PairingFlowProvider get _provider => pairingFlowProvider(widget.link);

  PairingFlow get _flow => ref.read(_provider.notifier);

  @override
  void dispose() {
    _pasted.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.connect);
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty || !mounted) return;
    _pasted.text = text;
    _flow.read(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(_provider, (_, next) {
      switch (next) {
        case PairDone():
          context.go(Routes.connect);
        case PairSignIn():
          context.go(Routes.continueFlow(pairingFlowKey));
        default:
      }
    });
    final step = ref.watch(_provider);
    final body = switch (step) {
      PairFailed(:final error) => ErrorState(
        key: const Key('pair.error'),
        error: error,
        onRetry: _flow.restart,
        onBack: _leave,
      ),
      PairConfirm(:final link) => _Confirm(
        link: link,
        busy: false,
        onConnect: () => unawaited(_flow.confirm()),
        onCancel: _flow.restart,
      ),
      PairRedeeming(:final link) => _Confirm(
        link: link,
        busy: true,
        onConnect: null,
        onCancel: null,
      ),
      PairSignIn() ||
      PairDone() => const Center(child: CircularProgressIndicator()),
      PairScan() => _Scan(
        controller: _pasted,
        onCode: _flow.read,
        onPaste: () => unawaited(_paste()),
      ),
    };
    return TixPage(title: l10n.pairTitle, body: body);
  }
}

class _Scan extends ConsumerWidget {
  const _Scan({
    required this.controller,
    required this.onCode,
    required this.onPaste,
  });

  final TextEditingController controller;
  final ValueChanged<String> onCode;
  final VoidCallback onPaste;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scanner = ref.watch(qrScannerProvider);
    return _Column(
      children: [
        if (scanner.supported) ...[
          Text(l10n.pairScanIntro),
          const SizedBox(height: TixSpace.s3),
          _CameraBox(scanner: scanner, onCode: onCode),
          const SizedBox(height: TixSpace.s5),
        ],
        TixTextField(
          fieldKey: const Key('pair.link'),
          controller: controller,
          label: l10n.pairPasteLabel,
          hint: l10n.pairPasteHint,
          help: l10n.pairPasteHelp,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onSubmitted: onCode,
          suffix: TixIconButton(
            key: const Key('pair.paste'),
            icon: Icons.content_paste,
            tooltip: l10n.pairPaste,
            onPressed: onPaste,
          ),
        ),
        const SizedBox(height: TixSpace.s4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TixButton.primary(
            key: const Key('pair.continue'),
            label: l10n.pairContinue,
            onPressed: () => onCode(controller.text),
          ),
        ),
      ],
    );
  }
}

class _Confirm extends StatelessWidget {
  const _Confirm({
    required this.link,
    required this.busy,
    required this.onConnect,
    required this.onCancel,
  });

  final PairingLink link;
  final bool busy;
  final VoidCallback? onConnect;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Column(
      key: const Key('pair.confirm'),
      children: [
        Text(
          l10n.pairConfirmTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: TixSpace.s2),
        Text(l10n.pairConfirmBody),
        const SizedBox(height: TixSpace.s4),
        TixPropertyList(
          children: [
            TixPropertyRow(
              label: l10n.pairServer,
              child: Text(link.baseUrl, key: const Key('pair.server')),
            ),
            TixPropertyRow(
              label: l10n.pairTenant,
              child: Text(link.tenant, key: const Key('pair.tenant')),
            ),
          ],
        ),
        if (link.plainHttp) ...[
          const SizedBox(height: TixSpace.s3),
          TixNotice(
            l10n.pairPlainHttp,
            key: const Key('pair.plainHttp'),
            tone: TixNoticeTone.warn,
          ),
        ],
        const SizedBox(height: TixSpace.s5),
        Wrap(
          spacing: TixSpace.s2,
          runSpacing: TixSpace.s2,
          children: [
            TixButton.primary(
              key: const Key('pair.connect'),
              label: l10n.pairConnect,
              busy: busy,
              onPressed: onConnect,
            ),
            TixButton.quiet(
              key: const Key('pair.cancel'),
              label: l10n.cancel,
              onPressed: onCancel,
            ),
          ],
        ),
      ],
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(TixSpace.gutter),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: TixMeasure.text),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

/// The camera's picture, reading QR codes until one is found. It closes the
/// camera when the app goes to the background and opens it again on return.
class _CameraBox extends StatefulWidget {
  const _CameraBox({required this.scanner, required this.onCode});

  final QrScanner scanner;
  final ValueChanged<String> onCode;

  @override
  State<_CameraBox> createState() => _CameraBoxState();
}

class _CameraBoxState extends State<_CameraBox> with WidgetsBindingObserver {
  QrScan? _scan;
  QrScanFailure? _failure;
  StreamSubscription<String>? _codes;
  bool _opening = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_failure == QrScanFailure.permissionDenied) {
        setState(() => _failure = null);
      }
      unawaited(_open());
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_close());
    }
  }

  Future<void> _open() async {
    if (_opening || _scan != null || _done || _failure != null) return;
    _opening = true;
    try {
      final scan = await widget.scanner.start();
      if (!mounted || _done) {
        await scan.stop();
        return;
      }
      _codes = scan.codes.listen(_found);
      setState(() => _scan = scan);
    } on QrScanException catch (e) {
      if (mounted) setState(() => _failure = e.failure);
    } finally {
      _opening = false;
    }
  }

  void _found(String text) {
    if (_done) return;
    _done = true;
    unawaited(_close());
    widget.onCode(text);
  }

  Future<void> _close() async {
    final scan = _scan;
    final codes = _codes;
    _scan = null;
    _codes = null;
    if (mounted) setState(() {});
    await Future.wait([?scan?.stop(), ?codes?.cancel()]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final scan = _scan;
    unawaited(_codes?.cancel());
    if (scan != null) unawaited(scan.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _failure;
    if (failure != null) {
      return TixNotice(
        switch (failure) {
          QrScanFailure.permissionDenied => l10n.pairCameraDenied,
          QrScanFailure.unavailable => l10n.pairCameraUnavailable,
        },
        key: const Key('pair.cameraFailure'),
        tone: TixNoticeTone.warn,
      );
    }
    final t = context.tix;
    final scan = _scan;
    return Semantics(
      label: l10n.pairScanIntro,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(TixRadius.lg),
        child: AspectRatio(
          aspectRatio: 1,
          child: ColoredBox(
            color: t.surface,
            child: scan == null
                ? const Center(child: CircularProgressIndicator())
                : FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox.square(
                      dimension: TixMeasure.field,
                      child: scan.preview(),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
