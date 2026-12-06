import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_service.dart';

part 'storefront/home_page.dart';
part 'storefront/catalog_page.dart';
part 'storefront/product_detail_page.dart';
part 'storefront/cart_page.dart';
part 'storefront/checkout_page.dart';
part 'storefront/orders_page.dart';
part 'storefront/shared_widgets.dart';
part 'storefront/profile_page.dart';
part 'storefront/admin_add_product_page.dart';

const _ink = Color(0xFF1D1433);
const _lime = Color(0xFFD4F54A);
const _lavender = Color(0xFFF2EDFF);
const _purple = Color(0xFFB99AEF);
const _muted = Color(0xFF817A91);
const _line = Color(0xFFE9E5F0);
const _shippingFee = 12000;

class PlantProduct {
  const PlantProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.stock,
  });

  final int id;
  final String name;
  final String category;
  final int price;
  final String imageUrl;
  final String description;
  final int stock;

  factory PlantProduct.fromJson(Map<String, dynamic> json) => PlantProduct(
    id: int.parse(json['id_produk'].toString()),
    name: json['nama_produk']?.toString() ?? '',
    category: json['nama_kategori']?.toString() ?? 'Tanaman',
    price: (num.tryParse(json['harga'].toString()) ?? 0).round(),
    imageUrl: json['gambar']?.toString() ?? '',
    description: json['deskripsi']?.toString() ?? '',
    stock: int.tryParse(json['stok'].toString()) ?? 0,
  );
}

class _CartLine {
  _CartLine(this.product, {required this.id, required this.quantity});

  final PlantProduct product;
  final int id;
  int quantity;
}

class _OrderRecord {
  _OrderRecord({
    required this.code,
    required this.itemCount,
    required this.total,
    required this.status,
    required this.imageUrl,
  });

  final String code;
  final int itemCount;
  final int total;
  final String status;
  final String? imageUrl;
}

enum _ShopScreen {
  home,
  catalog,
  detail,
  cart,
  checkout,
  orders,
  profile,
  addProduct,
}

class StorefrontPage extends StatefulWidget {
  const StorefrontPage({super.key, this.user});

  final AuthUser? user;

  @override
  State<StorefrontPage> createState() => _StorefrontPageState();
}

class _StorefrontPageState extends State<StorefrontPage> {
  _ShopScreen _screen = _ShopScreen.home;
  _ShopScreen _browseScreen = _ShopScreen.catalog;
  PlantProduct? _selectedProduct;
  final List<_CartLine> _cart = [];
  final List<_OrderRecord> _orders = [];
  final List<PlantProduct> _products = [];
  final List<Map<String, dynamic>> _categories = [];
  final List<Map<String, dynamic>> _addresses = [];
  bool _loading = true;
  bool _submitting = false;
  String? _loadError;
  int? _selectedAddressId;

  int get _cartCount => _cart.fold(0, (total, line) => total + line.quantity);

  bool get _isAdmin =>
      (ApiService.instance.user ?? widget.user)?.role.toLowerCase() == 'admin';

  int get _cartTotal => _cart.fold(
    0,
    (total, line) => total + line.product.price * line.quantity,
  );

  @override
  void initState() {
    super.initState();
    if (widget.user != null) _loadStorefront();
  }

  Future<void> _loadStorefront() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final results = await Future.wait([
        ApiService.instance.products(),
        ApiService.instance.categories(),
        ApiService.instance.cart(),
        ApiService.instance.addresses(),
        ApiService.instance.orders(),
      ]);
      final products = results[0].map(PlantProduct.fromJson).toList();
      final cart = results[2].map((row) {
        final product = PlantProduct.fromJson(row);
        return _CartLine(
          product,
          id: int.parse(row['id_keranjang'].toString()),
          quantity: int.parse(row['jumlah'].toString()),
        );
      }).toList();
      final addresses = results[3];
      final orders = results[4].map((row) {
        return _OrderRecord(
          code: 'BTQ-${row['id_pesanan']}',
          itemCount: int.tryParse(row['jumlah_item']?.toString() ?? '') ?? 0,
          total: (num.tryParse(row['total_harga'].toString()) ?? 0).round(),
          status: row['status_pesanan']?.toString() ?? 'Diproses',
          imageUrl: row['gambar']?.toString(),
        );
      }).toList();
      if (!mounted) return;
      setState(() {
        _products
          ..clear()
          ..addAll(products);
        _categories
          ..clear()
          ..addAll(results[1]);
        _cart
          ..clear()
          ..addAll(cart);
        _addresses
          ..clear()
          ..addAll(addresses);
        _orders
          ..clear()
          ..addAll(orders);
        _selectedAddressId = addresses.isEmpty
            ? null
            : int.parse(addresses.first['id_alamat'].toString());
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Gagal memuat data aplikasi: $error';
      });
    }
  }

  Future<void> _reloadCart() async {
    final rows = await ApiService.instance.cart();
    final updated = rows.map((row) {
      return _CartLine(
        PlantProduct.fromJson(row),
        id: int.parse(row['id_keranjang'].toString()),
        quantity: int.parse(row['jumlah'].toString()),
      );
    }).toList();
    if (mounted) {
      setState(() {
        _cart
          ..clear()
          ..addAll(updated);
      });
    }
  }

  Future<void> _showError(Object error) async {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error.toString())));
  }

  void _goToTab(int index) {
    setState(() {
      _selectedProduct = null;
      _screen = switch (index) {
        0 => _ShopScreen.home,
        1 => _ShopScreen.catalog,
        2 => _ShopScreen.cart,
        3 => _ShopScreen.orders,
        _ => _ShopScreen.profile,
      };
    });
  }

  void _goToAdminTab(int index) {
    _goToTab(switch (index) {
      0 => 0,
      1 => 1,
      2 => 3,
      _ => 4,
    });
  }

  int get _selectedAdminTab => switch (_screen) {
    _ShopScreen.home => 0,
    _ShopScreen.catalog => 1,
    _ShopScreen.orders => 2,
    _ShopScreen.profile => 3,
    _ => 0,
  };

  Future<void> _createProduct({
    required int categoryId,
    required String name,
    required String description,
    required int price,
    required int stock,
    required XFile image,
  }) async {
    await ApiService.instance.addProduct(
      categoryId: categoryId,
      name: name,
      description: description,
      price: price,
      stock: stock,
      image: image,
    );
    if (!mounted) return;

    setState(() => _screen = _ShopScreen.home);
    try {
      final rows = await ApiService.instance.products();
      if (!mounted) return;
      setState(() {
        _products
          ..clear()
          ..addAll(rows.map(PlantProduct.fromJson));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil ditambahkan.')),
      );
    } catch (error) {
      await _showError(
        'Produk tersimpan, tetapi daftar gagal diperbarui: $error',
      );
    }
  }

  void _openProduct(PlantProduct product) {
    setState(() {
      if (_screen == _ShopScreen.home || _screen == _ShopScreen.catalog) {
        _browseScreen = _screen;
      }
      _selectedProduct = product;
      _screen = _ShopScreen.detail;
    });
  }

  Future<void> _addToCart(PlantProduct product, [int quantity = 1]) async {
    if (product.stock < quantity) {
      await _showError('Stok produk tidak mencukupi.');
      return;
    }
    try {
      await ApiService.instance.addToCart(product.id, quantity);
      await _reloadCart();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk masuk ke keranjang.')),
        );
      }
    } catch (error) {
      await _showError(error);
    }
  }

  Future<void> _changeQuantity(_CartLine line, int change) async {
    final quantity = line.quantity + change;
    if (quantity < 1) return;
    try {
      await ApiService.instance.updateCartItem(line.id, quantity);
      await _reloadCart();
    } catch (error) {
      await _showError(error);
    }
  }

  Future<void> _removeFromCart(_CartLine line) async {
    try {
      await ApiService.instance.removeCartItem(line.id);
      await _reloadCart();
    } catch (error) {
      await _showError(error);
    }
  }

  void _startCheckout() {
    if (_cart.isEmpty) return;
    setState(() => _screen = _ShopScreen.checkout);
  }

  Future<void> _placeOrder(String paymentMethod) async {
    if (_cart.isEmpty || _selectedAddressId == null || _submitting) return;
    setState(() => _submitting = true);
    try {
      await ApiService.instance.checkout(
        addressId: _selectedAddressId!,
        paymentMethod: paymentMethod,
      );
      await _loadStorefront();
      if (mounted) setState(() => _screen = _ShopScreen.orders);
    } catch (error) {
      await _showError(error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _createAddress() async {
    final recipient = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah alamat'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: recipient,
                  decoration: const InputDecoration(labelText: 'Nama penerima'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Wajib diisi'
                      : null,
                ),
                TextFormField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Nomor telepon'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Wajib diisi'
                      : null,
                ),
                TextFormField(
                  controller: address,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alamat lengkap',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Wajib diisi'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (created == true) {
      try {
        await ApiService.instance.addAddress(
          recipient: recipient.text.trim(),
          phone: phone.text.trim(),
          address: address.text.trim(),
        );
        final rows = await ApiService.instance.addresses();
        if (mounted) {
          setState(() {
            _addresses
              ..clear()
              ..addAll(rows);
            _selectedAddressId = int.parse(rows.last['id_alamat'].toString());
          });
        }
      } catch (error) {
        await _showError(error);
      }
    }
    recipient.dispose();
    phone.dispose();
    address.dispose();
  }

  Future<void> _manageAddresses() async {
    final addAddress = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Alamat tersimpan'),
        content: SizedBox(
          width: double.maxFinite,
          child: _addresses.isEmpty
              ? const Text('Belum ada alamat tersimpan.')
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final address in _addresses)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          address['nama_penerima']?.toString() ?? 'Penerima',
                        ),
                        subtitle: Text(
                          '${address['no_telepon'] ?? ''}\n${address['alamat_lengkap'] ?? ''}',
                        ),
                      ),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Tambah alamat'),
          ),
        ],
      ),
    );
    if (addAddress == true) await _createAddress();
  }

  Future<void> _editProfile() async {
    final name = TextEditingController(text: widget.user?.name ?? '');
    final email = TextEditingController(text: widget.user?.email ?? '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah data diri'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Wajib diisi'
                    : null,
              ),
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => value == null || !value.contains('@')
                    ? 'Email tidak valid'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (saved == true) {
      try {
        await ApiService.instance.updateProfile(
          name: name.text.trim(),
          email: email.text.trim(),
        );
        if (mounted) setState(() {});
      } catch (error) {
        await _showError(error);
      }
    }
    name.dispose();
    email.dispose();
  }

  Future<void> _logout() async {
    await ApiService.instance.logout();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
    }
  }

  int get _selectedTab => switch (_screen) {
    _ShopScreen.home => 0,
    _ShopScreen.catalog => 1,
    _ShopScreen.cart => 2,
    _ShopScreen.orders => 3,
    _ShopScreen.profile => 4,
    _ShopScreen.detail => 1,
    _ShopScreen.checkout => 2,
    _ShopScreen.addProduct => 0,
  };

  @override
  Widget build(BuildContext context) {
    if (widget.user == null) {
      return const Scaffold(
        body: Center(child: Text('Silakan login untuk melanjutkan.')),
      );
    }
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _loadStorefront,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final showNavigation =
        _screen == _ShopScreen.home ||
        _screen == _ShopScreen.catalog ||
        _screen == _ShopScreen.orders ||
        _screen == _ShopScreen.profile;

    final page = switch (_screen) {
      _ShopScreen.home => _HomePage(
        userName: (ApiService.instance.user ?? widget.user!).name,
        products: _products,
        categories: _categories,
        cartCount: _cartCount,
        isAdmin: _isAdmin,
        onOpenCatalog: () => _goToTab(1),
        onOpenCart: () => _goToTab(2),
        onCreateProduct: () => setState(() => _screen = _ShopScreen.addProduct),
        onOpenProduct: _openProduct,
        onAddProduct: _addToCart,
      ),
      _ShopScreen.catalog => _CatalogPage(
        products: _products,
        categories: _categories,
        cartCount: _cartCount,
        isAdmin: _isAdmin,
        onOpenCart: () => _goToTab(2),
        onOpenProduct: _openProduct,
        onAddProduct: _isAdmin ? null : _addToCart,
      ),
      _ShopScreen.detail => _ProductDetailPage(
        product: _selectedProduct!,
        cartCount: _cartCount,
        isAdmin: _isAdmin,
        onBack: () => setState(() => _screen = _browseScreen),
        onOpenCart: () => _goToTab(2),
        onAddToCart: (product, quantity) {
          _addToCart(product, quantity);
          setState(() => _screen = _ShopScreen.cart);
        },
      ),
      _ShopScreen.cart => _CartPage(
        cart: _cart,
        total: _cartTotal,
        onChangeQuantity: _changeQuantity,
        onRemove: _removeFromCart,
        onBack: () => _goToTab(0),
        onContinueShopping: () => _goToTab(1),
        onCheckout: _startCheckout,
      ),
      _ShopScreen.checkout => _CheckoutPage(
        cart: _cart,
        total: _cartTotal,
        addresses: _addresses,
        selectedAddressId: _selectedAddressId,
        submitting: _submitting,
        onSelectAddress: (id) => setState(() => _selectedAddressId = id),
        onAddAddress: _createAddress,
        onBack: () => setState(() => _screen = _ShopScreen.cart),
        onPlaceOrder: _placeOrder,
      ),
      _ShopScreen.orders => _OrdersPage(orders: _orders),
      _ShopScreen.profile => _ProfilePage(
        user: ApiService.instance.user ?? widget.user!,
        isAdmin: _isAdmin,
        onOpenOrders: () => _goToTab(3),
        onEditProfile: _editProfile,
        onLogout: _logout,
        onManageAddresses: _manageAddresses,
      ),
      _ShopScreen.addProduct => _AdminAddProductPage(
        categories: _categories,
        onBack: () => setState(() => _screen = _ShopScreen.home),
        onCreateProduct: _createProduct,
      ),
    };

    return Scaffold(
      backgroundColor: Colors.white,
      body: showNavigation
          ? Stack(
              fit: StackFit.expand,
              children: [
                SafeArea(top: true, bottom: false, child: page),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _BottomNavigation(
                    selectedIndex: _isAdmin ? _selectedAdminTab : _selectedTab,
                    cartCount: _cartCount,
                    isAdmin: _isAdmin,
                    onTap: _isAdmin ? _goToAdminTab : _goToTab,
                  ),
                ),
              ],
            )
          : SafeArea(child: page),
    );
  }
}
