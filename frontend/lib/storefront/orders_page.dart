part of '../storefront.dart';

class _OrdersPage extends StatelessWidget {
  const _OrdersPage({required this.orders});

  final List<_OrderRecord> orders;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: _PageHeading(title: 'Pesanan'),
          ),
          Expanded(
            child: _EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              message: 'Pesanan yang kamu buat akan muncul di sini.',
            ),
          ),
        ],
      );
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _PageHeading(
                    title: 'Pesanan',
                    subtitle: '${orders.length} pesanan',
                  ),
                );
              }
              final order = orders[index - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: _OrderCard(order: order),
              );
            }, childCount: orders.length + 1),
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final _OrderRecord order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _surfaceDecoration(radius: 18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(order.code, style: _textStyle(11, _ink, true)),
              ),
              SizedBox(
                width: 42,
                height: 42,
                child: ProductAssetImage(
                  imageUrl: order.imageUrl,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: _lime,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(order.status, style: _textStyle(9, _ink, true)),
              ),
            ],
          ),
          const Divider(height: 20, color: _line),
          Row(
            children: [
              const Icon(Icons.local_florist_outlined, color: _ink, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${order.itemCount} produk',
                  style: _textStyle(10, _muted),
                ),
              ),
              Text(_rupiah(order.total), style: _textStyle(11, _ink, true)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var step = 0; step < 4; step++) ...[
                CircleAvatar(
                  radius: 8,
                  backgroundColor: step == 0 ? _lime : _line,
                  child: Icon(
                    step == 0 ? Icons.check : Icons.circle,
                    size: 8,
                    color: _ink,
                  ),
                ),
                if (step < 3)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: step == 0 ? _lime : _line,
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final label in ['Dibuat', 'Dikemas', 'Dikirim', 'Selesai'])
                Text(label, style: _textStyle(8, _muted)),
            ],
          ),
        ],
      ),
    );
  }
}
