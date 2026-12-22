import 'package:material_ui/material_ui.dart';
import 'shift_pages.dart';

class ShiftCatalogue extends StatelessWidget {
  const ShiftCatalogue({
    super.key,
    required this.records,
    required this.cards,
    required this.close,
  });
  final bool records;
  final List<ShiftCard> cards;
  final VoidCallback close;
  @override
  Widget build(BuildContext context) => ScenePage(
    scene: 'selection',
    title: records ? 'Kỷ lục cá nhân' : 'Chọn ca trực',
    align: MainAxisAlignment.spaceBetween,
    children: [...cards, ArtButton('Về menu', close)],
  );
}

class ShiftCard extends StatelessWidget {
  const ShiftCard({
    super.key,
    required this.number,
    required this.title,
    required this.destination,
    required this.completed,
    required this.unlocked,
    required this.thumbnail,
    this.record,
    this.select,
  });
  final int number;
  final String title, destination;
  final String? record;
  final Widget thumbnail;
  final bool completed, unlocked;
  final VoidCallback? select;
  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xf225414c),
    child: ListTile(
      enabled: unlocked,
      onTap: unlocked ? select : null,
      leading: SizedBox.square(dimension: 44, child: thumbnail),
      title: Text('Ca $number · $title'),
      subtitle: Text(
        '${completed
            ? 'Đã hoàn thành'
            : unlocked
            ? 'Đã mở'
            : 'Khóa'} · $destination\n'
        '${record ?? (unlocked ? 'Chưa có kỷ lục' : 'Hoàn thành ca ${number - 1} để mở')}',
      ),
      trailing: Icon(
        completed
            ? Icons.check
            : unlocked
            ? Icons.chevron_right
            : Icons.lock,
      ),
    ),
  );
}

class OrderBrief extends StatelessWidget {
  const OrderBrief({
    super.key,
    required this.title,
    required this.items,
    required this.delivery,
    required this.start,
    required this.back,
  });
  final String title, delivery;
  final List<String> items;
  final VoidCallback start, back;
  @override
  Widget build(BuildContext context) => ScenePage(
    scene: 'selection',
    title: title,
    align: MainAxisAlignment.spaceBetween,
    children: [
      ShiftReceipt(title: 'Phiếu đơn', lines: [...items, delivery]),
      Column(
        children: [
          ArtButton('Bắt đầu ca', start, primary: true),
          ArtButton('Quay lại', back),
        ],
      ),
    ],
  );
}

class CheckoutResult extends StatelessWidget {
  const CheckoutResult({
    super.key,
    required this.scene,
    required this.heading,
    required this.lines,
    required this.actions,
  });
  final String scene, heading;
  final List<String> lines;
  final List<ArtButton> actions;
  @override
  Widget build(BuildContext context) => ScenePage(
    scene: scene,
    align: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        heading,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (scene == 'loss')
            ...lines.map((s) => Text(s, textAlign: TextAlign.center))
          else
            ShiftReceipt(
              title: scene == 'manager'
                  ? 'Chứng nhận tân quản lý'
                  : 'Biên nhận giao hàng',
              manager: scene == 'manager',
              lines: lines,
            ),
          ...actions,
        ],
      ),
    ],
  );
}

class ShiftDialog extends StatelessWidget {
  const ShiftDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirm,
    required this.cancel,
  });
  final String title, message;
  final ArtButton confirm, cancel;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    content: Text(message),
    actions: [confirm, cancel],
  );
}
