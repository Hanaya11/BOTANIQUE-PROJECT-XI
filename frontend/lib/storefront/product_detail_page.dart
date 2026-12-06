part of '../storefront.dart';

class _ProductDetailPage extends StatefulWidget {
  const _ProductDetailPage({
    required this.product,
    required this.cartCount,
    required this.isAdmin,
    required this.onBack,
    required this.onOpenCart,
    required this.onAddToCart,
  });

  final PlantProduct product;
  final int cartCount;
  final bool isAdmin;
  final VoidCallback onBack;
  final VoidCallback onOpenCart;
  final void Function(PlantProduct, int) onAddToCart;

  @override
  State<_ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<_ProductDetailPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Column(
      children: [
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: _line)),
          ),
          child: Row(
            children: [
              _IconCircle(icon: Icons.arrow_back, onTap: widget.onBack),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 16,
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (!widget.isAdmin)
                _IconCircle(
                  icon: Icons.shopping_bag_outlined,
                  badge: widget.cartCount,
                  onTap: widget.onOpenCart,
                )
              else
                const SizedBox(width: 38),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: Colors.white,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      LayoutBuilder(
                        builder: (context, constraints) => Container(
                          height: (constraints.maxWidth * 1.08).clamp(
                            280.0,
                            420.0,
                          ),
                          decoration: BoxDecoration(
                            color: _lavender,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ProductAssetImage(
                            imageUrl: product.imageUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 52,
                          height: 52,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _ink, width: 1),
                          ),
                          child: ProductAssetImage(
                            imageUrl: product.imageUrl,
                            fit: BoxFit.cover,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: _textStyle(19, _ink, true),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  product.category,
                                  style: _textStyle(12, _muted),
                                ),
                              ],
                            ),
                          ),
                          _IconCircle(
                            icon: Icons.favorite_border,
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Fitur favorit belum tersedia di server.',
                                    ),
                                  ),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            _rupiah(product.price),
                            style: _textStyle(23, _ink, true),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 15,
                            color: _muted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Stok ${product.stock}',
                            style: _textStyle(11, _muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text('Deskripsi', style: _textStyle(15, _ink, true)),
                      const SizedBox(height: 6),
                      Text(
                        product.description.isEmpty
                            ? 'Belum ada deskripsi untuk produk ini.'
                            : product.description,
                        style: _textStyle(12, _muted).copyWith(height: 1.5),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Perawatan tanaman',
                        style: _textStyle(15, _ink, true),
                      ),
                      const SizedBox(height: 9),
                      const Row(
                        children: [
                          Expanded(
                            child: _CareInfo(
                              icon: Icons.wb_sunny_outlined,
                              label: 'Cahaya',
                              value: 'Tidak langsung',
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: _CareInfo(
                              icon: Icons.water_drop_outlined,
                              label: 'Penyiraman',
                              value: '2-3x seminggu',
                            ),
                          ),
                        ],
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!widget.isAdmin)
          _ProductPurchaseBar(
            product: product,
            quantity: _quantity,
            onQuantityChanged: (value) => setState(() => _quantity = value),
            onAddToCart: () => widget.onAddToCart(product, _quantity),
          ),
      ],
    );
  }
}

class _ProductPurchaseBar extends StatelessWidget {
  const _ProductPurchaseBar({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
    required this.onAddToCart,
  });

  final PlantProduct product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Jumlah', style: _textStyle(12, _muted)),
                  const SizedBox(height: 6),
                  _QuantitySelector(
                    quantity: quantity,
                    onChanged: onQuantityChanged,
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Total harga', style: _textStyle(12, _muted)),
                  const SizedBox(height: 4),
                  Text(
                    _rupiah(product.price * quantity),
                    style: _textStyle(18, _ink, true),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: product.stock < quantity ? null : onAddToCart,
              style: FilledButton.styleFrom(
                backgroundColor: _lime,
                foregroundColor: _ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 19),
              label: Text(
                'Tambah ke Keranjang',
                style: _textStyle(15, _ink, true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CareInfo extends StatelessWidget {
  const _CareInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _ink),
          const SizedBox(height: 6),
          Text(label, style: _textStyle(9, _muted)),
          Text(value, style: _textStyle(10, _ink, true)),
        ],
      ),
    );
  }
}
