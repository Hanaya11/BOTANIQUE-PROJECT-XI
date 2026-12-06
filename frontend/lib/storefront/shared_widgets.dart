part of '../storefront.dart';

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.products,
    required this.onOpenProduct,
    required this.onAddProduct,
  });

  final List<PlantProduct> products;
  final ValueChanged<PlantProduct> onOpenProduct;
  final void Function(PlantProduct)? onAddProduct;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.73,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        final onAddProduct = this.onAddProduct;
        return _ProductCard(
          product: product,
          onTap: () => onOpenProduct(product),
          onAdd: onAddProduct == null ? null : () => onAddProduct(product),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final PlantProduct product;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 5,
      shadowColor: _ink.withValues(alpha: 0.22),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ProductAssetImage(
                        imageUrl: product.imageUrl,
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    if (onAdd != null)
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Material(
                          color: _ink,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: onAdd,
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 29,
                              height: 29,
                              child: Icon(Icons.add, color: _lime, size: 18),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _textStyle(11, _ink, true),
              ),
              const SizedBox(height: 3),
              Text(product.category, style: _textStyle(9, _muted)),
              const SizedBox(height: 5),
              Text(_rupiah(product.price), style: _textStyle(11, _ink, true)),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductAssetImage extends StatelessWidget {
  const ProductAssetImage({
    this.assetPath,
    this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final String? assetPath;
  final String? imageUrl;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              fit: fit,
              errorBuilder: (context, error, stackTrace) => _imageFallback(),
            )
          : assetPath != null
          ? Image.asset(
              assetPath!,
              fit: fit,
              errorBuilder: (context, error, stackTrace) => _imageFallback(),
            )
          : _imageFallback(),
    );
  }

  Widget _imageFallback() => Container(
    color: _purple.withValues(alpha: 0.28),
    alignment: Alignment.center,
    child: Icon(
      Icons.local_florist_outlined,
      size: 46,
      color: _ink.withValues(alpha: 0.65),
    ),
  );
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          _IconCircle(icon: Icons.arrow_back, onTap: onBack!),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _textStyle(19, _ink, true)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: _textStyle(10, _muted)),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: _textStyle(14, _ink, true))),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: _ink,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(action, style: _textStyle(9, _ink, true)),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _ink : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? _ink : _line),
          boxShadow: selected
              ? null
              : [
                  BoxShadow(
                    color: _ink.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Text(
          label,
          style: _textStyle(9, selected ? Colors.white : _ink, true),
        ),
      ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  const _IconCircle({required this.icon, this.badge = 0, this.onTap});

  final IconData icon;
  final int badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: _ink),
          ),
          if (badge > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: const BoxDecoration(
                  color: _lime,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$badge',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onChanged,
    this.compact = false,
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 23.0 : 31.0;
    return Container(
      padding: EdgeInsets.all(compact ? 2 : 3),
      decoration: BoxDecoration(
        color: _ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuantityButton(
            icon: Icons.remove,
            size: buttonSize,
            onTap: () => onChanged((quantity - 1).clamp(1, 999)),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 13),
            child: Text('$quantity', style: _textStyle(10, Colors.white, true)),
          ),
          _QuantityButton(
            icon: Icons.add,
            size: buttonSize,
            onTap: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: _lime, shape: BoxShape.circle),
        child: Icon(icon, size: size * 0.62, color: _ink),
      ),
    );
  }
}

class _StickyAction extends StatelessWidget {
  const _StickyAction({
    required this.label,
    required this.price,
    required this.onPressed,
    this.horizontalPadding = 18,
  });

  final String label;
  final String price;
  final VoidCallback? onPressed;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        10,
        horizontalPadding,
        14,
      ),
      color: Colors.white,
      child: SizedBox(
        height: 47,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: _lime,
            foregroundColor: _ink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15),
          ),
          child: Row(
            children: [
              Expanded(child: Text(label, style: _textStyle(11, _ink, true))),
              Text(price, style: _textStyle(11, _ink, true)),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: _textStyle(10, _muted))),
        Text(amount, style: _textStyle(10, _ink, true)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: _ink.withValues(alpha: 0.45)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: _textStyle(15, _ink, true),
            ),
            const SizedBox(height: 5),
            Text(
              message,
              textAlign: TextAlign.center,
              style: _textStyle(10, _muted),
            ),
            if (buttonLabel != null && onPressed != null) ...[
              const SizedBox(height: 15),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: _ink,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  buttonLabel!,
                  style: _textStyle(10, Colors.white, true),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({
    required this.selectedIndex,
    required this.cartCount,
    required this.isAdmin,
    required this.onTap,
  });

  final int selectedIndex;
  final int cartCount;
  final bool isAdmin;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final items = isAdmin
        ? const [
            (Icons.home_outlined, 'Beranda'),
            (Icons.grid_view_rounded, 'Produk'),
            (Icons.receipt_long_outlined, 'Pesanan'),
            (Icons.person_outline_rounded, 'Profile'),
          ]
        : const [
            (Icons.home_outlined, 'Beranda'),
            (Icons.grid_view_rounded, 'Katalog'),
            (Icons.shopping_bag_outlined, 'Keranjang'),
            (Icons.receipt_long_outlined, 'Pesanan'),
            (Icons.person_outline_rounded, 'Profile'),
          ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            color: _ink,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: _ink.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var index = 0; index < items.length; index++)
                Tooltip(
                  message: items[index].$2,
                  child: InkWell(
                    onTap: () => onTap(index),
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 48,
                      height: 42,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: selectedIndex == index ? 38 : 34,
                            height: selectedIndex == index ? 38 : 34,
                            decoration: BoxDecoration(
                              color: selectedIndex == index
                                  ? _lime
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              items[index].$1,
                              color: selectedIndex == index
                                  ? _ink
                                  : Colors.white,
                              size: 20,
                            ),
                          ),
                          if (!isAdmin && index == 2 && cartCount > 0)
                            Positioned(
                              right: 3,
                              top: 1,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$cartCount',
                                  style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    color: _ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

TextStyle _textStyle(double size, Color color, [bool bold = false]) {
  return GoogleFonts.poppins(
    fontSize: size < 12 ? 12 : size,
    color: color,
    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
  );
}

String _rupiah(int amount) {
  final digits = amount.toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp $formatted';
}

List<BoxShadow> get _surfaceShadow => [
  BoxShadow(
    color: _ink.withValues(alpha: 0.18),
    blurRadius: 16,
    offset: const Offset(0, 6),
  ),
];

BoxDecoration _surfaceDecoration({double radius = 16}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: _line),
  boxShadow: _surfaceShadow,
);
