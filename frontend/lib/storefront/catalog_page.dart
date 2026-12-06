part of '../storefront.dart';

class _CatalogPage extends StatefulWidget {
  const _CatalogPage({
    required this.products,
    required this.categories,
    required this.cartCount,
    required this.isAdmin,
    required this.onOpenCart,
    required this.onOpenProduct,
    required this.onAddProduct,
  });

  final List<PlantProduct> products;
  final List<Map<String, dynamic>> categories;
  final int cartCount;
  final bool isAdmin;
  final VoidCallback onOpenCart;
  final ValueChanged<PlantProduct> onOpenProduct;
  final void Function(PlantProduct)? onAddProduct;

  @override
  State<_CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<_CatalogPage> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'Semua';
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filters = [
      'Semua',
      ...widget.categories
          .map((category) => category['nama_kategori']?.toString() ?? '')
          .where((name) => name.isNotEmpty),
    ];
    final filteredProducts = widget.products.where((product) {
      final matchesName = product.name.toLowerCase().contains(query);
      final matchesCategory =
          _selectedFilter == 'Semua' || product.category == _selectedFilter;
      return matchesName && matchesCategory;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _PageHeading(
                title: widget.isAdmin ? 'Produk' : 'Katalog',
                subtitle: '${filteredProducts.length} produk tersedia',
                trailing: widget.isAdmin
                    ? null
                    : _IconCircle(
                        icon: Icons.shopping_bag_outlined,
                        badge: widget.cartCount,
                        onTap: widget.onOpenCart,
                      ),
              ),
              const SizedBox(height: 15),
              Container(
                decoration: _surfaceDecoration(radius: 15),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: _textStyle(12, _ink),
                  decoration: InputDecoration(
                    hintText: 'Cari tanaman favorit...',
                    hintStyle: _textStyle(11, _muted),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: _muted,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 13),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      for (final filter in filters) ...[
                        _FilterChip(
                          label: filter,
                          selected: _selectedFilter == filter,
                          onTap: () => setState(() => _selectedFilter = filter),
                        ),
                        const SizedBox(width: 7),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (filteredProducts.isEmpty)
                const _EmptyState(
                  icon: Icons.search_off,
                  title: 'Produk tidak ditemukan',
                  message: 'Coba kata kunci atau kategori lain.',
                )
              else
                _ProductGrid(
                  products: filteredProducts,
                  onOpenProduct: widget.onOpenProduct,
                  onAddProduct: widget.onAddProduct,
                ),
              const SizedBox(height: 12),
            ]),
          ),
        ),
      ],
    );
  }
}
