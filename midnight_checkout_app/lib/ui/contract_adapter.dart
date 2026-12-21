import 'package:midnight_checkout/game/contract.dart';

import 'models/ui_models.dart';

/// Strongly typed bridge between `lib/game/contract.dart` and `lib/ui/`.
/// Because `AppView == UiAppState` and `GameFeedback == UiFeedbackEvent`,
/// these pass through with zero reflection or runtime overhead.
class ContractAdapter {
  const ContractAdapter._();

  static UiAppState mapView(AppView view) => view;

  static UiFeedbackEvent mapFeedback(GameFeedback feedback) => feedback;
}
