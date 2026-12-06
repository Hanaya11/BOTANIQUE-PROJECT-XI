part of '../storefront.dart';

class _CartPage extends StatelessWidget {
  const _CartPage({
    required this.cart,
    required this.total,
    required this.onChangeQuantity,
    required this.onRemove,
    required this.onBack,
    required this.onContinueShopping,
    required this.onCheckout,
  });

  final List<_CartLine> cart;
  final int total;
  final void Function(_CartLine, int) onChangeQuantity;
  final ValueChanged<_CartLine> onRemove;
  final VoidCallback onBack;
  final VoidCallback onContinueShopping;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: _PageHeading(title: 'Keranjang', onBack: onBack),
          ),
          Expanded(
            child: _EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Keranjangmu masih kosong',
              message: 'Yuk, temukan tanaman favoritmu.',
              buttonLabel: 'Lihat Katalog',
              onPressed: onContinueShopping,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: _PageHeading(
            title: 'Keranjang',
            subtitle: '${cart.length} produk',
            onBack: onBack,
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
            itemCount: cart.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final line = cart[index];
              return _CartProductCard(
                line: line,
                onQuantityChanged: (change) => onChangeQuantity(line, change),
                onRemove: () => onRemove(line),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: _line)),
            boxShadow: _surfaceShadow,
          ),
          child: Column(
            children: [
              _PriceRow(label: 'Subtotal', amount: _rupiah(total)),
              const SizedBox(height: 5),
              _PriceRow(label: 'Ongkir', amount: 'Dihitung saat checkout'),
              const SizedBox(height: 12),
              _StickyAction(
                label: 'Checkout',
                price: _rupiah(total),
                onPressed: onCheckout,
                horizontalPadding: 0,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CartProductCard extends StatelessWidget {
  const _CartProductCard({
    required this.line,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final _CartLine line;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: _surfaceDecoration(radius: 17),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            height: 70,
            child: ProductAssetImage(
              imageUrl: line.product.imageUrl,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _textStyle(12, _ink, true),
                ),
                const SizedBox(height: 4),
                Text(
                  _rupiah(line.product.price),
                  style: _textStyle(11, _ink, true),
                ),
                const SizedBox(height: 7),
                _QuantitySelector(
                  quantity: line.quantity,
                  compact: true,
                  onChanged: (newQuantity) =>
                      onQuantityChanged(newQuantity - line.quantity),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline, size: 19, color: _muted),
          ),
        ],
      ),
    );
  }
}
