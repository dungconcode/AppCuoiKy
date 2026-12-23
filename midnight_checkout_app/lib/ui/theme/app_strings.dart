import '../models/ui_models.dart';

/// Complete English (default) & Vietnamese localization dictionary for Midnight Checkout.
class AppStrings {
  const AppStrings(this.language);

  final UiLanguage language;

  bool get isEn => language == UiLanguage.en;

  static AppStrings of(UiLanguage lang) => AppStrings(lang);

  String get adjustBoardCamera => isEn ? 'Adjust view' : 'Chỉnh góc';
  String get finishBoardCamera => isEn ? 'Done' : 'Xong';
  String get resetBoardCamera => isEn ? 'Reset view' : 'Đặt lại góc';
  String get dragBoardCamera => isEn
      ? 'Drag sideways to rotate, up or down to tilt.'
      : 'Kéo ngang để xoay, kéo lên hoặc xuống để nâng hạ góc.';

  String get changeBoardView =>
      isEn ? 'Tap to change view' : 'Bấm để đổi góc nhìn';

  String get loadingBoard => isEn ? 'Loading 3D map' : 'Đang tải bản đồ 3D';
  String get boardLoadFailed =>
      isEn ? 'Could not load the 3D map.' : 'Không tải được bản đồ 3D.';
  String get retryBoardLoad => isEn ? 'Reload 3D' : 'Tải lại 3D';
  String get playFlatBoard => isEn ? 'Play on the 2D map' : 'Chơi bản đồ 2D';
  String get switchToFlatBoard => isEn ? '2D map' : 'Bản đồ 2D';
  String get switchToBoard3d => isEn ? '3D map' : 'Bản đồ 3D';

  String boardCameraMode(bool firstPerson) => isEn
      ? (firstPerson ? '3D · First person' : '3D · Third person')
      : (firstPerson ? '3D · Góc nhìn thứ 1' : '3D · Góc nhìn thứ 3');

  String boardCameraHint(bool firstPerson) => isEn
      ? (firstPerson
            ? 'Controls follow the view. Switch to third person.'
            : 'Controls follow the grid. Switch to first person.')
      : (firstPerson
            ? 'Điều khiển theo hướng nhìn. Chuyển sang góc nhìn thứ 3.'
            : 'Điều khiển theo hướng lưới. Chuyển sang góc nhìn thứ 1.');

  // --- Shift 1 story intro ---
  String get shiftIntroHeader =>
      isEn ? 'SHIFT 01 · PROLOGUE' : 'CA 01 · MỞ ĐẦU';
  String get shiftIntroSkip => isEn ? '>>> Skip' : '>>> Bỏ qua';
  String get shiftIntroNext => isEn ? 'Tap to continue' : 'Chạm để tiếp tục';
  String get shiftIntroStart =>
      isEn ? 'Tap to start the shift' : 'Chạm để bắt đầu ca';
  String shiftIntroProgress(int current, int total) =>
      isEn ? 'Panel $current of $total' : 'Cảnh $current trên $total';

  List<({String title, String caption, String? dialogue})>
  get shiftIntroPanels => isEn
      ? const [
          (
            title: 'The cost of going home',
            caption: 'Linh was a university student barely getting by. Her mother was seriously ill back home, so Linh worked every shift she could to pay the medical bills.',
            dialogue: null,
          ),
          (
            title: 'The flyer',
            caption: 'One morning on her way to class, Linh spotted a flyer from a convenience store she had never seen before. The pay stopped her in her tracks.',
            dialogue: '30,000,000 VND per day.',
          ),
          (
            title: 'Hired on the spot',
            caption: 'Linh went to the store that night to apply. The manager wore black from head to toe and a mask with a frozen smile. The moment he saw her, he shook her hand.',
            dialogue: '“You’re hired. You start tonight.”',
          ),
          (
            title: 'The first shift',
            caption: 'On Linh’s first shift, the freezer bell rang on its own. The lights flickered. Something moved between the shelves.',
            dialogue: '“Hello? Is someone there?”',
          ),
        ]
      : const [
          (
            title: 'Tiền thuốc cho mẹ',
            caption: 'Linh là sinh viên đại học, tiền sinh hoạt còn chẳng đủ. Mẹ cô ở quê lâm bệnh nặng, nên Linh nhận hết những ca làm có thể để lo viện phí cho mẹ.',
            dialogue: null,
          ),
          (
            title: 'Tờ tuyển dụng',
            caption: 'Một buổi sáng trên đường đến lớp, Linh thấy tờ tuyển dụng của một cửa hàng tiện lợi lạ. Mức lương khiến cô dừng bước.',
            dialogue: '30.000.000 đồng mỗi ngày.',
          ),
          (
            title: 'Nhận việc ngay trong đêm',
            caption: 'Đêm đó, Linh đến cửa hàng xin việc. Người quản lý mặc đồ đen từ đầu đến chân, đeo chiếc mặt nạ có nụ cười cứng đờ. Vừa thấy Linh, ông đã bắt tay cô.',
            dialogue: '“Cô được nhận. Bắt đầu ngay tối nay.”',
          ),
          (
            title: 'Ca trực đầu tiên',
            caption: 'Ngay trong ca đầu, chuông tủ lạnh tự reo. Đèn chớp tắt. Có thứ gì đó vừa lướt qua giữa các dãy kệ.',
            dialogue: '“Có… có ai ở đó không?”',
          ),
        ];

  // --- Splash & Main Menu ---
  String get splashLoading =>
      isEn ? 'Loading saved shift...' : 'Đang đọc phiên đã lưu...';
  String get splashPreparing =>
      isEn ? 'Preparing shift...' : 'Đang chuẩn bị ca trực...';
  String get splashLoadingResult =>
      isEn ? 'Loading result...' : 'Đang tải kết quả...';
  String get splashLoadingReceipt =>
      isEn ? 'Loading receipt...' : 'Đang tải biên nhận...';
  String get splashLoadingCert =>
      isEn ? 'Loading certificate...' : 'Đang tải chứng nhận...';
  String get splashOrderMissing =>
      isEn ? 'Order slip not found.' : 'Không tìm thấy phiếu đơn.';

  String get menuSubtitle =>
      isEn ? 'HAUNTED CONVENIENCE STORE' : 'CỬA HÀNG TIỆN LỢI ÁM ẢNH';
  String get menuTagline =>
      isEn ? 'Survive the night shift' : 'Hãy sống sót qua ca đêm';
  String savedSessionBanner(int level, int collected, int total) => isEn
      ? 'Shift $level, $collected/$total items collected'
      : 'Ca $level, đã lấy $collected/$total món';
  String get btnContinue => isEn ? 'Continue' : 'Chơi tiếp';
  String get btnNewGame => isEn ? 'New Game' : 'Chơi mới';
  String get btnSelectShift => isEn ? 'Select Shift' : 'Chọn ca';
  String get btnRecords => isEn ? 'Records' : 'Kỷ lục';
  String get btnSettings => isEn ? 'Settings' : 'Cài đặt';

  // --- Shift / Level Catalog ---
  String get storeProgressTag => isEn ? 'STORE PROGRESS' : 'TIẾN ĐỘ CỬA HÀNG';
  String get selectShiftTitle =>
      isEn ? 'Pick a camera to start' : 'Chọn camera để vào ca';
  String get personalRecordsTitle =>
      isEn ? 'Personal Records' : 'Kỷ lục cá nhân';
  String shiftStatusTag(int num, bool completed, bool unlocked) {
    final code = num.toString().padLeft(2, '0');
    if (isEn) {
      final state = completed
          ? 'COMPLETED'
          : unlocked
          ? 'UNLOCKED'
          : 'LOCKED';
      return 'SHIFT $code / $state';
    }
    final state = completed
        ? 'ĐÃ HOÀN THÀNH'
        : unlocked
        ? 'ĐÃ MỞ'
        : 'KHÓA';
    return 'CA $code / $state';
  }

  String get noSignal => isEn ? 'No signal yet' : 'Chưa có tín hiệu';
  String wishLookingFor(String item) =>
      isEn ? 'Looking for: $item' : 'Đang tìm: $item';
  String unlockRequirement(int prevLevel) => isEn
      ? 'Complete Shift $prevLevel to unlock'
      : 'Hoàn thành ca $prevLevel để mở';
  String lockedNotice(int level) => isEn
      ? 'Shift $level is locked · Complete Shift ${level - 1} to unlock.'
      : 'Ca $level đang khóa · Hoàn thành ca ${level - 1} để mở.';
  String get noRecordYet => isEn ? 'No record yet' : 'Chưa có kỷ lục';
  String stepsLabel(int steps) => isEn ? '$steps steps' : '$steps bước';
  String get btnBackToMenu => isEn ? 'Main Menu' : 'Về menu';
  String get btnBackToMenuFull => isEn ? 'Main Menu' : 'Về menu chính';

  // --- Order Brief ---
  String orderBriefTag(int num) {
    final code = num.toString().padLeft(2, '0');
    return isEn ? 'SHIFT $code / ORDER SLIP' : 'CA $code / PHIẾU ĐƠN';
  }

  String deliverDeadlineLine(String destination, int seconds) => isEn
      ? 'Deliver to $destination · Target ${seconds}s'
      : 'Giao tại ${localizeDestination(destination).toLowerCase()} · Hẹn $seconds giây';
  String get btnStartShift => isEn ? 'Start Shift' : 'Bắt đầu ca';
  String get btnBack => isEn ? 'Back' : 'Quay lại';

  // --- Gameplay HUD & Controls ---
  String hudTitle(int level, String subtitleTag) => isEn
      ? 'Shift $level · ${localizeSubtitleTag(level, subtitleTag)}'
      : 'Ca $level · ${localizeSubtitleTag(level, subtitleTag)}';
  String hudStats(int gridSize, int items, int ghosts, int optimalSteps) => isEn
      ? '$gridSize×$gridSize · $items items, $ghosts ghosts · Target $optimalSteps steps'
      : '$gridSize×$gridSize · $items món, $ghosts ma · Mục tiêu $optimalSteps bước';
  String hudOrderPrefix(int num) {
    final code = num.toString().padLeft(2, '0');
    return isEn ? 'SHIFT $code / ORDER:' : 'CA $code / PHIẾU ĐƠN:';
  }

  String earlyExitMissing(List<String> itemNames) {
    final localized = itemNames.map(localizeItemName).toList();
    return isEn
        ? 'Missing ${localized.length} items · ${localized.join(", ")}'
        : 'Còn thiếu ${itemNames.length} món · ${itemNames.join(", ")}';
  }

  String destinationLabel(String destination) => isEn
      ? 'Deliver: ${localizeDestination(destination)}'
      : 'Điểm giao: ${localizeDestination(destination)}';
  String get badgeSlowed => isEn ? 'Slowed' : 'Chậm';
  String get btnFlashlight => isEn ? 'Light' : 'Đèn pin';
  String get btnAimLight => isEn ? 'Aim' : 'Xoay đèn';
  String get btnSprint => isEn ? 'Sprint' : 'Tăng tốc';
  String get btnWait => isEn ? 'Wait' : 'Chờ';

  // --- Pause & Modals ---
  String get pauseTitle => isEn ? 'Paused' : 'Tạm dừng';
  String shiftPill(int num) => isEn ? 'Shift $num' : 'Ca $num';
  String itemsPill(int got, int total) =>
      isEn ? '$got/$total items' : '$got/$total món';
  String get btnResume => isEn ? 'Resume' : 'Tiếp tục';
  String get btnRestart => isEn ? 'Restart' : 'Chơi lại';
  String get btnSaveAndExit => isEn ? 'Save & Exit' : 'Lưu và thoát';

  String get confirmRestartTitle => isEn ? 'Restart Shift?' : 'Bắt đầu lại ca?';
  String get confirmRestartBody => isEn
      ? 'Current shift progress will reset to the start.'
      : 'Đơn hiện tại sẽ quay về đầu ca.';
  String get btnCancel => isEn ? 'Cancel' : 'Hủy';

  String get confirmExitTitle => isEn ? 'Return to Menu?' : 'Về menu chính?';
  String confirmExitBody(int steps) => isEn
      ? 'Your shift is saved at step $steps.'
      : 'Ca trực được lưu tại bước thứ $steps.';
  String get btnStay => isEn ? 'Stay' : 'Ở lại';

  String get confirmReplaceTitle =>
      isEn ? 'Replace Saved Shift?' : 'Thay phiên đang lưu?';
  String confirmReplaceSavedInfo(int level, int steps, int got, int total) =>
      isEn
      ? 'Saved Shift $level ($steps steps, $got/$total items) will be overwritten.'
      : 'Phiên dở tại Ca $level ($steps bước, $got/$total món) sẽ bị thay thế.';
  String confirmReplaceTarget(int target) => isEn
      ? 'Start a new run on Shift $target?'
      : 'Bắt đầu lượt mới ở Ca $target?';
  String get btnStartNewShift => isEn ? 'Start New Shift' : 'Bắt đầu ca mới';

  String get continueSavedTitle =>
      isEn ? 'Continue Saved Shift' : 'Tiếp tục phiên đã lưu';
  String linhPositionLine(int row, int col) =>
      isEn ? 'Linh at row $row, col $col' : 'Linh ở hàng $row, cột $col';

  String get saveErrorTitle => isEn ? 'Save Failed' : 'Chưa lưu được lượt';
  String get saveErrorDefault => isEn
      ? 'Your previous position is still safe in storage.'
      : 'Vị trí trước đó vẫn còn trong bản lưu.';
  String get btnRetrySave => isEn ? 'Retry Save' : 'Thử lưu lại';

  // --- Caught (Loss) ---
  String get recLabel => isEn ? 'REC' : 'ĐANG GHI';
  String get caughtTitle => isEn ? 'Linh Was Kept' : 'Linh bị giữ lại';
  String get caughtStory => isEn
      ? "CCTV caught someone walking out of the store.\nThey were wearing Linh's name tag."
      : 'Camera thấy một người rời khỏi cửa hàng.\nTrên áo người đó là thẻ tên của Linh.';
  String shiftTitleLine(int level, String title) => isEn
      ? 'Shift $level · ${localizeLevelTitle(level, title)}'
      : 'Ca $level · ${localizeLevelTitle(level, title)}';
  String get btnRetryShift =>
      isEn ? 'Replay from the start' : 'Xem lại từ đầu ca';
  String get btnBackToLevels =>
      isEn ? 'Pick another camera' : 'Chọn camera khác';

  // --- Level Complete ---
  String get winTitle => isEn ? 'Order Delivered' : 'Đã giao đủ đơn';
  String get onTimeTag => isEn ? 'On Time' : 'Đúng hẹn';
  String get lateTag => isEn ? 'Late' : 'Trễ hẹn';
  String unlockedShiftTag(int nextLevel) =>
      isEn ? ' · Shift $nextLevel Unlocked' : ' · Đã mở ca $nextLevel';
  String get newPersonalRecord =>
      isEn ? 'New personal record' : 'Kỷ lục cá nhân mới';
  String get rowTime => isEn ? 'Time' : 'Thời gian';
  String get rowSteps => isEn ? 'Steps' : 'Số bước';
  String get rowItemsDelivered => isEn ? 'Items Delivered' : 'Món đã giao';
  String previousBestLine(int steps, String formattedTime) => isEn
      ? 'Previous best: $steps steps · $formattedTime'
      : 'Kỷ lục trước: $steps bước · $formattedTime';
  String get btnNextShift => isEn ? 'Next Shift' : 'Ca tiếp theo';

  // --- Promotion (Shift 6) ---
  String get promoTopTag =>
      isEn ? 'All shifts cleared' : 'Đã hoàn thành tất cả ca trực';
  String get promoTitle =>
      isEn ? 'Congratulations,\nnew manager!' : 'Chúc mừng\nquản lý mới!';
  String get promoSubtitle => isEn
      ? 'Linh received the Midnight Checkout key'
      : 'Linh nhận chìa khóa Midnight Checkout';
  String get promoCertHeader =>
      isEn ? 'New manager certificate' : 'Chứng nhận tân quản lý';
  String get promoRowShifts => isEn ? 'Total Shifts' : 'Tổng ca trực';
  String promoShiftsVal(int done, int total) =>
      isEn ? '$done/$total shifts' : '$done/$total ca trực';
  String get promoRowTime => isEn ? 'Total Time' : 'Tổng thời gian';
  String get promoRowRole => isEn ? 'New Role' : 'Chức vụ mới';
  String promoRoleVal(String role) => isEn ? 'Night manager' : role;
  String get promoRowFinalOrder => isEn ? 'Final Order' : 'Đơn cuối';
  String promoFinalOrderVal(int got, int total) =>
      isEn ? '$got/$total items' : '$got/$total món';
  String get promoFooterNote => isEn
      ? 'The store handed its keys to Linh.'
      : 'Cửa hàng đã giao chìa khóa cho Linh.';
  String get btnReplayShift => isEn ? 'Replay Shift' : 'Chơi lại ca';
  String get btnAchievements => isEn ? 'Records' : 'Thành tích';

  // --- Settings ---
  String get settingsTag => isEn ? 'OPTIONS' : 'TÙY CHỌN';
  String get settingsTitle => isEn ? 'Settings' : 'Cài đặt';
  String get settingsLanguage => isEn ? 'Language' : 'Ngôn ngữ';
  String get settingsLanguageSub =>
      isEn ? 'Choose game display language' : 'Chọn ngôn ngữ hiển thị';
  String get settingsSound => isEn ? 'Sound' : 'Âm thanh';
  String get settingsSoundSub =>
      isEn ? 'Short sound cues while playing' : 'Âm báo ngắn khi chơi';
  String get settingsVibration => isEn ? 'Vibration' : 'Rung';
  String get settingsVibrationSub =>
      isEn ? 'Wall bumps and ghost encounters' : 'Va tường và bị bắt';
  String get settingsReduceMotion =>
      isEn ? 'Reduce Motion' : 'Giảm chuyển động';
  String get settingsReduceMotionSub =>
      isEn ? 'Shorten visual transitions' : 'Rút ngắn hiệu ứng hình ảnh';
  String get settingsControls => isEn ? 'Controls' : 'Điều khiển';
  String get settingsControlsSub => isEn
      ? 'Swipe on the maze or use the joystick'
      : 'Vuốt trên bản đồ hoặc dùng cần điều khiển';

  // --- Data-driven Vietnamese -> English lookup tables ---
  String localizeLevelTitle(int levelNumber, String rawTitle) {
    if (!isEn) {
      return switch (rawTitle) {
        'The Shadowless Shopper' => 'Vị khách không có bóng',
        'The Freezer Bell' => 'Chuông tủ đông',
        'The Recipient Named Linh' => 'Người nhận tên Linh',
        'Stocktake at 03:00' => 'Kiểm kho lúc 03:00',
        'The Last Delivery' => 'Chuyến giao cuối cùng',
        'The Manager’s Key' => 'Chìa khóa quản lý',
        _ => rawTitle,
      };
    }
    switch (levelNumber) {
      case 1:
        return 'The Shadowless Shopper';
      case 2:
        return 'Chiller Alarm Bell';
      case 3:
        return 'Recipient Named Linh';
      case 4:
        return 'Stock Check at 03:00';
      case 5:
        return 'The Final Delivery';
      case 6:
        return "Manager's Key";
      default:
        return rawTitle;
    }
  }

  String localizeSubtitleTag(int levelNumber, String rawTag) {
    // The two-phase rules publish the ghost type itself as the tag.
    switch (rawTag) {
      case 'normal':
        return isEn ? 'Normal Ghost' : 'Ma thường';
      case 'invisible':
        return isEn ? 'Invisible Ghost' : 'Ma tàng hình';
      case 'water':
        return isEn ? 'Water Ghost' : 'Ma nước';
    }
    if (!isEn) return rawTag;
    switch (levelNumber) {
      case 1:
        return 'Normal Ghost';
      case 2:
        return 'Invisible Ghost';
      case 3:
        return 'Water Ghost';
      default:
        return localizeLevelTitle(levelNumber, rawTag);
    }
  }

  String localizeDestination(String rawDest) {
    if (!isEn) {
      return rawDest == 'Checkout counter' ? 'Quầy thu ngân' : rawDest;
    }
    const map = <String, String>{
      'Quầy thu ngân': 'Checkout Counter',
      'Chuông nhận hàng số 2': 'Delivery Bell #2',
      'Cửa nhận hàng phía sau': 'Back Receiving Door',
      'Chuông kiểm kho': 'Stockroom Bell',
      'Cửa xuất hàng cuối': 'Final Loading Door',
      'Văn phòng quản lý': "Manager's Office",
    };
    return map[rawDest] ?? rawDest;
  }

  String localizeItemName(String rawName) {
    if (!isEn) return rawName;
    const map = <String, String>{
      'Hộp cơm': 'Bento Box',
      'Chai nước': 'Water Bottle',
      'Sữa': 'Milk',
      'Pin': 'Batteries',
      'Bánh mì': 'Bread',
      'Mì ly': 'Cup Noodles',
      'Khăn giấy': 'Tissues',
      'Đèn pin': 'Flashlight',
      'Nước suối': 'Spring Water',
      'Chìa khóa quản lý': "Manager's Key",
    };
    return map[rawName] ?? rawName;
  }

  // =========================================================================
  // Two-Phase Shift §5 Exact Bilingual UI Keys
  // =========================================================================

  String get shiftPhaseNormal => isEn ? 'Normal shift' : 'Ca bình thường';
  String get shiftPhaseGlitch => isEn ? 'Signal lost' : 'Mất tín hiệu';
  String get shiftPhaseHaunted => isEn ? 'Haunted shift' : 'Ca ma ám';
  String get livingOrderTitle => isEn ? 'Customer order' : 'Đơn của khách';
  String get normalOrderWarning => isEn
      ? 'Entering checkout submits your bag. Bring exactly what the customer ordered.'
      : 'Bước vào quầy sẽ nộp giỏ hàng. Hãy mang đúng các món khách đã gọi.';
  String livingOrderLine(String item, int count) => '$item ×$count';
  String get bagTitle => isEn ? 'Carry bag' : 'Giỏ hàng';
  String bagCapacity(int used, int capacity) =>
      isEn ? 'Bag $used/$capacity' : 'Giỏ $used/$capacity';
  String get bagEmptySlot => isEn ? 'Empty slot' : 'Ô trống';
  String bagSelectedItem(String item) =>
      isEn ? 'Selected: $item' : 'Đã chọn: $item';
  String get bagWrongBadge => isEn ? 'Wrong item' : 'Sai món';
  String get bagFullWarning => isEn
      ? 'Bag full. Return a wrong item to free a slot.'
      : 'Giỏ đã đầy. Trả món sai để trống một ô.';
  String wrongPickup(String item) =>
      isEn ? '$item is not on this order.' : '$item không có trong đơn.';
  String get returnWrongItem => isEn ? 'Return wrong item' : 'Trả món sai';
  String returnAtOrigin(String item, int row, int col) => isEn
      ? 'Return $item to row $row, column $col.'
      : 'Mang $item về hàng $row, cột $col.';
  String get returnSelectWrongItem =>
      isEn ? 'Select a wrong item to return it.' : 'Chọn món sai cần trả.';
  String get returnNotAtOrigin => isEn
      ? 'Stand at the original pickup spot.'
      : 'Hãy đứng tại ô đã nhặt món.';
  String itemReturned(String item) => isEn
      ? 'Returned $item. One slot is free.'
      : 'Đã trả $item. Giỏ trống thêm một ô.';
  String get livingOrderAccepted =>
      isEn ? 'Exact order accepted.' : 'Đã giao đúng đơn.';
  String get glitchCaption => isEn
      ? 'The signal cuts out. Someone else is on shift.'
      : 'Tín hiệu vụt tắt. Có người khác vào ca.';
  String get hauntedOrderTitle =>
      isEn ? 'After-hours order' : 'Đơn sau nửa đêm';
  String hauntedCargoProgress(int collected, int total) => isEn
      ? 'Haunted cargo: $collected/$total'
      : 'Hàng ca ma: $collected/$total';
  String get hauntedCheckoutRearm => isEn
      ? 'Leave the counter, then come back with the order.'
      : 'Rời quầy rồi quay lại khi đã đủ đơn.';
  String hauntedCheckoutMissing(int count, String items) => isEn
      ? 'Still missing $count ${count == 1 ? 'item' : 'items'}: $items.'
      : 'Còn thiếu $count món: $items.';
  String get wishPocketEmpty =>
      isEn ? 'Wish pocket empty' : 'Túi tâm nguyện trống';
  String wishPocketHeld(String item) =>
      isEn ? 'Carrying: $item' : 'Đang mang: $item';
  String get wishPocketLiberated =>
      isEn ? 'Ghost liberated' : 'Đã giải thoát hồn ma';
  String get wishHandOverHint => isEn
      ? 'Come close to hand over the wish item.'
      : 'Đến gần để trao đồ tâm nguyện.';
  String get ghostAlertLabel =>
      isEn ? 'The ghost spotted you.' : 'Ma đã phát hiện bạn.';
  String get liberationTitle =>
      isEn ? 'Ghost liberated' : 'Đã giải thoát hồn ma';
  String get liberationSkip => isEn ? 'Skip' : 'Bỏ qua';
  String get shelfBlocked =>
      isEn ? 'Blocked by a shelf.' : 'Bị chặn bởi kệ hàng.';
  String get rankingRule => isEn
      ? 'Ranking rule: More stars → Fewer steps → Faster time'
      : 'Quy tắc xếp hạng: Nhiều sao hơn → Ít bước hơn → Thời gian nhanh hơn';

  String normalCheckoutWrong(String items) => isEn
      ? 'Return these items to their original shelves: $items.'
      : 'Mang món sai về đúng kệ cũ: $items.';
  String get demonLossTitle =>
      isEn ? 'The customer was a demon' : 'Vị khách là quỷ';
  String get demonLossBody => isEn
      ? 'The customer rejected the bag. Linh never made it out.'
      : 'Vị khách từ chối giỏ hàng. Linh không thoát ra được.';
  String demonLossMissing(String items) =>
      isEn ? 'Missing: $items' : 'Còn thiếu: $items';
  String demonLossWrong(String items) =>
      isEn ? 'Wrong items: $items' : 'Sai món: $items';
  String get ghostLossTitle => isEn ? 'Linh was caught' : 'Linh bị giữ lại';
  String ghostLossNoWish(String ghost, String item) => isEn
      ? 'Linh met $ghost without $item.'
      : 'Linh gặp $ghost khi chưa mang $item.';
  String get starCheckoutCondition =>
      isEn ? 'Deliver the haunted order' : 'Giao đủ đơn ca ma';
  String get starLiberationCondition =>
      isEn ? 'Liberate the ghost' : 'Giải thoát hồn ma';
  String starParCondition(int par) => isEn
      ? 'Finish in $par total steps or fewer'
      : 'Hoàn thành trong không quá $par bước';
  String get starConditionMet => isEn ? 'Met' : 'Đã đạt';
  String get starConditionNotMet => isEn ? 'Not met' : 'Chưa đạt';
  String starOutcome(int stars) => isEn ? '$stars/3 stars' : '$stars/3 sao';
  String starBreakdown(int normal, int haunted, int total) => isEn
      ? 'Normal $normal + Haunted $haunted = $total steps'
      : 'Ca thường $normal + Ca ma $haunted = $total bước';
  String starParExceeded(int count) =>
      isEn ? '$count steps over the target' : 'Vượt mốc $count bước';
  String starBest(int stars) => isEn ? 'Best: $stars/3' : 'Cao nhất: $stars/3';
  String get starNoRating =>
      isEn ? 'No star rating for this ruleset' : 'Chưa có sao theo bộ luật này';
  String get starThreeTitle => isEn ? 'Outstanding!' : 'Hoàn thành xuất sắc!';

  // --- SKU, Wish, Customer & Ghost names ---
  String skuName(String sku) => switch (sku) {
    'bento' => isEn ? 'Bento Box' : 'Hộp cơm',
    'water' => isEn ? 'Bottled Water' : 'Chai nước',
    'milk' => isEn ? 'Milk' : 'Sữa',
    'battery' => isEn ? 'Batteries' : 'Pin',
    'bread' => isEn ? 'Bread' : 'Bánh mì',
    'noodles' => isEn ? 'Cup Noodles' : 'Mì ly',
    'tissues' => isEn ? 'Tissues' : 'Khăn giấy',
    'flashlight' => isEn ? 'Flashlight' : 'Đèn pin',
    'manager_key' => isEn ? 'Manager’s Key' : 'Chìa khóa quản lý',
    _ => sku,
  };

  String wishName(String wishId) => switch (wishId) {
    'wishLighter' => isEn ? 'Brass Lighter' : 'Bật lửa đồng',
    'wishSealedWater' =>
      isEn ? 'Sealed Water Bottle' : 'Chai nước còn niêm phong',
    'wishTowel' => isEn ? 'Folded Towel' : 'Khăn gấp',
    'wishRaincoat' => isEn ? 'Old Raincoat' : 'Áo mưa cũ',
    'wishGiftNoodles' => isEn ? 'Gift Noodles' : 'Mì gói buộc nơ',
    'wishDeskKey' => isEn ? 'Brass Desk Key' : 'Chìa khóa bàn làm việc',
    _ => wishId,
  };

  String customerName(String customerId) => switch (customerId) {
    'customer01' => isEn ? 'Night guard' : 'Bảo vệ ca đêm',
    'customer02' => isEn ? 'Commuter' : 'Khách đi làm',
    'customer03' => isEn ? 'Rain-soaked courier' : 'Người giao hàng ướt mưa',
    'customer04' => isEn ? 'Stock clerk' : 'Nhân viên kiểm kho',
    'customer05' => isEn ? 'Truck driver' : 'Tài xế xe tải',
    'customer06' => isEn ? 'Office visitor' : 'Khách đến văn phòng',
    _ => customerId,
  };

  String ghostName(String ghostId) => switch (ghostId) {
    'ghost01' => isEn ? 'Uncle Tu' : 'Ông Tư',
    'ghost02' => 'Mai',
    'ghost03' => isEn ? 'Hue' : 'Huệ',
    'ghost04' => isEn ? 'Madam Van' : 'Bà Vân',
    'ghost05' => isEn ? 'Khai' : 'Khải',
    'ghost06' => isEn ? 'Mr. Lam' : 'Ông Lâm',
    _ => ghostId,
  };

  // --- Dialogue ---
  String customerOrderLine(String items) =>
      isEn ? 'I’ll take $items, please.' : 'Cho tôi $items nhé.';
  String get customerDemonLine =>
      isEn ? 'That isn’t what I ordered.' : 'Đây đâu phải đồ tôi gọi.';

  String ghostWishFoundLine(String ghostId) => switch (ghostId) {
    'ghost01' =>
      isEn
          ? 'This chipped lighter belongs to the night guard.'
          : 'Chiếc bật lửa sứt góc này là của bác bảo vệ ca đêm.',
    'ghost02' =>
      isEn
          ? 'The seal is untouched. Mai never got her break.'
          : 'Chai còn nguyên niêm. Chị Mai chưa kịp nghỉ giải lao.',
    'ghost03' =>
      isEn
          ? 'Hue always folded her towel this way.'
          : 'Chị Huệ lúc nào cũng gấp khăn theo kiểu này.',
    'ghost04' =>
      isEn
          ? 'Someone hung this raincoat up to dry years ago.'
          : 'Ai đó treo chiếc áo mưa này hong khô từ nhiều năm trước.',
    'ghost05' =>
      isEn
          ? 'These noodles are tied like a gift.'
          : 'Gói mì này được buộc nơ như một món quà.',
    'ghost06' =>
      isEn
          ? 'This little key belongs to a desk drawer.'
          : 'Chìa nhỏ này dùng mở ngăn bàn làm việc.',
    _ => '',
  };

  String ghostCaughtLine(String ghostId) => switch (ghostId) {
    'ghost01' =>
      isEn
          ? 'You don’t leave until someone takes your place.'
          : 'Chưa có người thay thì cô chưa được về.',
    'ghost02' =>
      isEn
          ? 'Quiet. I’m still waiting for my break.'
          : 'Im nào. Tôi vẫn đang chờ tới giờ nghỉ.',
    'ghost03' =>
      isEn
          ? 'Your name is on the slip. Come inside.'
          : 'Trên phiếu có tên cô. Vào đây đi.',
    'ghost04' =>
      isEn
          ? 'The count is short. You’ll stay until it balances.'
          : 'Kiểm kho vẫn còn thiếu. Cô ở lại đến khi đủ.',
    'ghost05' => isEn ? 'The truck’s leaving. Get in.' : 'Xe sắp chạy. Lên đi.',
    'ghost06' =>
      isEn
          ? 'Write your name on the roster. You take my shift now.'
          : 'Ghi tên cô vào sổ. Từ giờ cô trực thay tôi.',
    _ => '',
  };

  String ghostLiberatedLine(String ghostId) => switch (ghostId) {
    'ghost01' =>
      isEn
          ? 'My lighter. I used it on the last break I ever took. Thank you.'
          : 'Bật lửa của tôi. Lần nghỉ cuối cùng, tôi đã dùng nó. Cảm ơn cô.',
    'ghost02' =>
      isEn
          ? 'You kept it cold for me. I can go home now.'
          : 'Cô vẫn giữ lạnh cho tôi. Giờ tôi về nhà được rồi.',
    'ghost03' =>
      isEn
          ? 'It’s dry. I’d forgotten what that felt like.'
          : 'Khăn còn khô. Tôi quên mất cảm giác ấy rồi.',
    'ghost04' =>
      isEn
          ? 'My raincoat. So I really can walk out that door.'
          : 'Áo mưa của tôi. Vậy là tôi thật sự có thể bước ra khỏi cửa.',
    'ghost05' =>
      isEn
          ? 'For my little one. Let me take it home.'
          : 'Của con tôi. Để tôi mang về cho con.',
    'ghost06' =>
      isEn
          ? 'The drawer is open. No one has to sign in after me.'
          : 'Ngăn bàn đã mở. Sẽ không còn ai phải ghi tên trực sau tôi.',
    _ => '',
  };

  String phaseLabel(UiShiftPhase phase) => switch (phase) {
    UiShiftPhase.normal => shiftPhaseNormal,
    UiShiftPhase.glitchPending => shiftPhaseGlitch,
    UiShiftPhase.haunted ||
    UiShiftPhase.liberationPresentation ||
    UiShiftPhase.won ||
    UiShiftPhase.lostGhostCaught => shiftPhaseHaunted,
    UiShiftPhase.lostCustomerDemon => shiftPhaseNormal,
  };

  String localizeSkuList(List<String> skus) => skus.map(skuName).join(', ');

  String? localizeNotice(UiNoticeMessage? notice) {
    if (notice == null || notice.kind == UiNoticeKind.none) return null;
    switch (notice.kind) {
      case UiNoticeKind.none:
        return null;
      case UiNoticeKind.wrongPickup:
        return wrongPickup(skuName(notice.sku ?? ''));
      case UiNoticeKind.bagFull:
        return bagFullWarning;
      case UiNoticeKind.itemReturned:
        return itemReturned(skuName(notice.sku ?? ''));
      case UiNoticeKind.returnSelectWrongItem:
        return returnSelectWrongItem;
      case UiNoticeKind.returnNotAtOrigin:
        return returnNotAtOrigin;
      case UiNoticeKind.returnAtOrigin:
        final p = notice.pos ?? const UiGridPos(1, 1);
        return returnAtOrigin(skuName(notice.sku ?? ''), p.row, p.col);
      case UiNoticeKind.livingOrderAccepted:
        return livingOrderAccepted;
      case UiNoticeKind.normalCheckoutIncomplete:
        return [
          if (notice.missingSkus.isNotEmpty)
            hauntedCheckoutMissing(
              notice.missingSkus.length,
              localizeSkuList(notice.missingSkus),
            ),
          if (notice.wrongSkus.isNotEmpty)
            normalCheckoutWrong(localizeSkuList(notice.wrongSkus)),
        ].join('\n');
      case UiNoticeKind.hauntedCheckoutRearm:
        return hauntedCheckoutRearm;
      case UiNoticeKind.hauntedCheckoutMissing:
        return hauntedCheckoutMissing(
          notice.missingSkus.length,
          localizeSkuList(notice.missingSkus),
        );
      case UiNoticeKind.wishFound:
        return ghostWishFoundLine(notice.ghostId ?? '');
      case UiNoticeKind.ghostAlert:
        return ghostAlertLabel;
      case UiNoticeKind.wallBump:
        return shelfBlocked;
    }
  }
}
