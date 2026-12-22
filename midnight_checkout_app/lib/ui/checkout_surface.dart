import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'checkout_view.dart';
import 'models/ui_models.dart';
import 'store_board.dart';

/// Stateful owner of decoded art. Keep mounted across snapshot revisions.
class CheckoutSurface extends StatefulWidget {
  const CheckoutSurface({
    super.key,
    required this.state,
    required this.actions,
  });
  final UiAppState state;
  final UiCallbacks actions;

  @override
  State<CheckoutSurface> createState() => _CheckoutSurfaceState();
}

class _CheckoutSurfaceState extends State<CheckoutSurface> {
  BoardArt? art;
  Object? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loaded = await BoardArt.load(rootBundle);
      if (!mounted) {
        loaded.dispose();
        return;
      }
      setState(() => art = loaded);
    } catch (failure) {
      if (mounted) setState(() => error = failure);
    }
  }

  @override
  void dispose() {
    art?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loaded = art;
    if (loaded != null) {
      return CheckoutView(
        state: widget.state,
        actions: widget.actions,
        art: loaded,
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: error == null
              ? const CircularProgressIndicator(
                  semanticsLabel: 'Đang tải hình ảnh cửa hàng',
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Không tải được hình ảnh cửa hàng.'),
                    TextButton(
                      onPressed: () {
                        setState(() => error = null);
                        _load();
                      },
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
