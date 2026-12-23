import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// One local WebGL surface per gameplay route. The board only reads snapshots.
/// Flutter owns input, navigation and accessibility.
class MazeBoard3d extends StatefulWidget {
  const MazeBoard3d({
    super.key,
    required this.frame,
    required this.fallback,
    this.onLoadChanged,
    this.flat = false,
  });

  final Map<String, Object?> frame;
  final Widget fallback;
  final VoidCallback? onLoadChanged;

  /// Show [fallback] and release the WebView.
  final bool flat;

  static bool get usesWebView =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) &&
      !Platform.environment.containsKey('FLUTTER_TEST');

  @override
  State<MazeBoard3d> createState() => MazeBoard3dState();
}

enum Board3dLoad { loading, presented, failed }

class MazeBoard3dState extends State<MazeBoard3d> with WidgetsBindingObserver {
  static Future<Map<String, dynamic>>? _cachedManifest;
  final Set<String> _requested = {};
  WebViewController? _controller;
  Timer? _timeout;
  bool _ready = false;
  String? _presentedRun;
  bool _failed = false;
  bool _sending = false;
  bool _foreground = true;
  Map<String, Object?>? _pending;
  String? _lastPayload;
  int _attempt = 0;

  Board3dLoad loadFor(String run) {
    if (_failed) return Board3dLoad.failed;
    return _presentedRun == run ? Board3dLoad.presented : Board3dLoad.loading;
  }

  bool _isCurrent(int attempt) => mounted && !_failed && attempt == _attempt;

  @override
  void initState() {
    super.initState();
    if (!MazeBoard3d.usesWebView) return;
    WidgetsBinding.instance.addObserver(this);
    if (widget.flat) return;
    _pending = widget.frame;
    _initialize(_attempt);
  }

  Future<void> _initialize(int attempt) async {
    _startTimeout(attempt);
    try {
      final controller = WebViewController();
      _controller = controller;
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(const Color(0x00000000));
      await controller.addJavaScriptChannel(
        'MidnightBoard',
        onMessageReceived: (message) => _message(message, attempt),
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              Uri.tryParse(request.url)?.scheme == 'file'
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) _fail(error.description, attempt);
          },
        ),
      );
      if (!_isCurrent(attempt)) return;
      await controller.loadFlutterAsset('assets/board_3d/index.html');
      if (_isCurrent(attempt)) setState(() {});
    } catch (error) {
      _fail(error, attempt);
    }
  }

  void _startTimeout(int attempt) {
    _timeout?.cancel();
    _timeout = Timer(
      const Duration(seconds: 20),
      () => _fail('Timed out waiting for a rendered 3D frame', attempt),
    );
  }

  void _message(JavaScriptMessage message, int attempt) {
    if (!_isCurrent(attempt)) return;
    final text = message.message;
    if (text == 'ready') {
      if (_ready) return;
      _ready = true;
      _send();
      unawaited(_loadReturnEdgeIcon(attempt));
    } else if (text.startsWith('presented:')) {
      final run = text.substring('presented:'.length);
      if (run != widget.frame['run'] || _presentedRun == run) return;
      _timeout?.cancel();
      _presentedRun = run;
      widget.onLoadChanged?.call();
    } else if (text.startsWith('need:')) {
      final id = text.substring(5);
      if (_requested.add(id)) unawaited(_loadModel(id, attempt));
    } else if (text.startsWith('error:')) {
      _fail(text.substring(6), attempt);
    }
  }

  Future<void> _loadReturnEdgeIcon(int attempt) async {
    try {
      final bytes = await rootBundle.load(
        'assets/ui/two_phase/icon_return_edge_arrow.png',
      );
      if (!_isCurrent(attempt)) return;
      final image = base64Encode(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final uri = jsonEncode('data:image/png;base64,$image');
      await _controller!.runJavaScript(
        'window.mcBoard.setReturnEdgeIcon($uri);',
      );
    } catch (error) {
      debugPrint('Midnight Checkout return edge icon: $error');
    }
  }

  static Future<Map<String, dynamic>> _manifest() =>
      _cachedManifest ??= rootBundle
          .loadString('assets/data/assets_3d_manifest.json')
          .then(
            (source) =>
                (jsonDecode(source) as Map)['assets'] as Map<String, dynamic>,
          );

  Future<void> _loadModel(String id, int attempt) async {
    try {
      final entry = (await _manifest())[id] as Map<String, dynamic>?;
      if (entry == null) throw StateError('Unknown 3D asset: $id');
      final bytes = await rootBundle.load(entry['path'] as String);
      if (!_isCurrent(attempt)) return;
      final payload = jsonEncode([
        id,
        base64Encode(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        ),
        entry['scale'],
        entry['yOffset'],
      ]);
      await _controller!.runJavaScript('window.mcBoard.register(...$payload);');
    } catch (error) {
      _fail(error, attempt);
    }
  }

  void _fail(Object error, int attempt) {
    if (!_isCurrent(attempt)) return;
    debugPrint('Midnight Checkout 3D board: $error');
    _timeout?.cancel();
    _releaseCanvas();
    setState(() => _failed = true);
    widget.onLoadChanged?.call();
  }

  void retry() {
    if (!_failed) return;
    setState(_reset);
    widget.onLoadChanged?.call();
    unawaited(_initialize(_attempt));
  }

  void _reset() {
    _attempt++;
    _controller = null;
    _failed = false;
    _ready = false;
    _sending = false;
    _presentedRun = null;
    _lastPayload = null;
    _requested.clear();
    _pending = widget.frame;
  }

  void _releaseCanvas() {
    final controller = _controller;
    if (controller != null) {
      unawaited(
        controller
            .runJavaScript('window.mcBoard?.dispose();')
            .catchError((Object _) {}),
      );
    }
  }

  @override
  void didUpdateWidget(covariant MazeBoard3d oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!MazeBoard3d.usesWebView) return;
    if (oldWidget.flat != widget.flat) {
      _timeout?.cancel();
      if (!_failed) _releaseCanvas();
      _reset();
      if (!widget.flat) unawaited(_initialize(_attempt));
      return;
    }
    if (widget.flat) return;
    if (!_failed) {
      if (oldWidget.frame['run'] != widget.frame['run']) {
        _presentedRun = null;
        _startTimeout(_attempt);
      }
      _pending = widget.frame;
      _send();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _pending = widget.frame;
    _send();
  }

  Future<void> _send() async {
    if (!_ready || _sending || _failed) return;
    final attempt = _attempt;
    _sending = true;
    try {
      // Coalesce frames if the platform channel takes longer than a Flutter tick.
      while (_isCurrent(attempt) && _pending != null) {
        final frame = _pending!;
        _pending = null;
        final payload = jsonEncode({
          ...frame,
          if (!_foreground) 'paused': true,
        });
        if (payload == _lastPayload) continue;
        await _controller!.runJavaScript('window.mcBoard.update($payload);');
        if (!_isCurrent(attempt)) return;
        _lastPayload = payload;
      }
    } catch (error) {
      _fail(error, attempt);
    } finally {
      if (attempt == _attempt) _sending = false;
    }
  }

  @override
  void dispose() {
    if (MazeBoard3d.usesWebView) WidgetsBinding.instance.removeObserver(this);
    _timeout?.cancel();
    _releaseCanvas();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!MazeBoard3d.usesWebView || widget.flat) return widget.fallback;
    final controller = _controller;
    if (controller == null || _failed) return const SizedBox.expand();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: WebViewWidget(key: ValueKey(_attempt), controller: controller),
      ),
    );
  }
}
