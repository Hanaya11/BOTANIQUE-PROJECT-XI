part of '../storefront.dart';

class _HomePage extends StatelessWidget {
  const _HomePage({
    required this.userName,
    required this.products,
    required this.categories,
    required this.cartCount,
    required this.isAdmin,
    required this.onOpenCatalog,
    required this.onOpenCart,
    required this.onCreateProduct,
    required this.onOpenProduct,
    required this.onAddProduct,
  });

  final String userName;
  final List<PlantProduct> products;
  final List<Map<String, dynamic>> categories;
  final int cartCount;
  final bool isAdmin;
  final VoidCallback onOpenCatalog;
  final VoidCallback onOpenCart;
  final VoidCallback onCreateProduct;
  final ValueChanged<PlantProduct> onOpenProduct;
  final void Function(PlantProduct) onAddProduct;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: Column(
            children: [
              _HomeTopBar(
                userName: userName,
                cartCount: cartCount,
                isAdmin: isAdmin,
                onCartTap: onOpenCart,
                onCreateProduct: onCreateProduct,
              ),
              const SizedBox(height: 18),
              _HomeHero(onExplore: onOpenCatalog),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _SectionHeading(
                      title: 'Kategori',
                      action: 'Lihat semua',
                      onAction: onOpenCatalog,
                    ),
                    const SizedBox(height: 10),
                    _CategoryRow(categories: categories, onTap: onOpenCatalog),
                    const SizedBox(height: 20),
                    _SectionHeading(
                      title: 'Semua Produk',
                      action: 'Lihat semua',
                      onAction: onOpenCatalog,
                    ),
                    const SizedBox(height: 10),
                    if (products.isEmpty)
                      const _EmptyState(
                        icon: Icons.local_florist_outlined,
                        title: 'Belum ada produk',
                        message: 'Produk akan muncul di sini setelah tersedia.',
                      )
                    else
                      _ProductGrid(
                        products: products,
                        onOpenProduct: onOpenProduct,
                        onAddProduct: isAdmin ? null : onAddProduct,
                      ),
                    const SizedBox(height: 12),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({
    required this.userName,
    required this.cartCount,
    required this.isAdmin,
    required this.onCartTap,
    required this.onCreateProduct,
  });

  final String userName;
  final int cartCount;
  final bool isAdmin;
  final VoidCallback onCartTap;
  final VoidCallback onCreateProduct;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Halo, $userName!', style: _textStyle(13, _muted)),
              const SizedBox(height: 2),
              Text(
                isAdmin ? 'Kelola produk Botanique' : 'Mau cari tanaman apa?',
                style: _textStyle(17, _ink, true),
              ),
            ],
          ),
        ),
        if (isAdmin)
          Tooltip(
            message: 'Tambah produk',
            child: _IconCircle(icon: Icons.add_rounded, onTap: onCreateProduct),
          )
        else
          _IconCircle(
            icon: Icons.shopping_bag_outlined,
            badge: cartCount,
            onTap: onCartTap,
          ),
      ],
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 154,
      child: Material(
        color: _purple,
        elevation: 5,
        shadowColor: _ink.withValues(alpha: 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: _line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/img/homepage_botanique.jpeg',
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 17, 120, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grow With Nature.',
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: onExplore,
                    style: FilledButton.styleFrom(
                      backgroundColor: _lime,
                      foregroundColor: _ink,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text('Jelajahi', style: _textStyle(11, _ink, true)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.categories, required this.onTap});

  final List<Map<String, dynamic>> categories;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.spa_outlined,
      Icons.local_florist_outlined,
      Icons.grass_outlined,
    ];
    final visibleCategories = categories.take(3).toList();
    if (visibleCategories.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        for (var index = 0; index < visibleCategories.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: _line),
                  boxShadow: [
                    BoxShadow(
                      color: _ink.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icons[index % icons.length], size: 17, color: _ink),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        visibleCategories[index]['nama_kategori']?.toString() ??
                            'Tanaman',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _textStyle(10, _ink, true),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
