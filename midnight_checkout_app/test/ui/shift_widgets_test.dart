import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midnight_checkout/ui/shift_flow.dart';
import 'package:midnight_checkout/ui/shift_floor.dart';

void main() {
  testWidgets('Ca khóa bỏ qua thao tác chọn', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShiftCard(
            number: 2,
            title: 'Tiếng chuông tủ lạnh',
            destination: 'Chuông số 2',
            completed: false,
            unlocked: false,
            thumbnail: const SizedBox(),
            select: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(ListTile));
    expect(taps, 0);
    expect(find.textContaining('Hoàn thành ca 1 để mở'), findsOneWidget);
  });

  testWidgets('Giữ đèn và chạm hướng chỉ gửi lệnh ngắm', (tester) async {
    final moves = <AxisDirection>[], aims = <AxisDirection>[];
    var toggles = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShiftControls(
            move: moves.add,
            aim: aims.add,
            light: () => toggles++,
            sprint: null,
            waitTurn: null,
            lightCount: 0,
            sprintCount: 0,
            lightOn: true,
          ),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Đèn pin')),
      pointer: 1,
    );
    await tester.pump(const Duration(milliseconds: 650));
    await tester.tap(find.byTooltip('Ngắm phải'), pointer: 2);
    await finger.up();
    await tester.pump();
    expect(aims, [AxisDirection.right]);
    expect(moves, isEmpty);
    expect(toggles, 0);
    await tester.tap(find.byTooltip('Đi lên'));
    expect(moves, [AxisDirection.up]);
  });
}
