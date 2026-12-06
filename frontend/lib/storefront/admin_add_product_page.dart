part of '../storefront.dart';

typedef _CreateProductCallback =
    Future<void> Function({
      required int categoryId,
      required String name,
      required String description,
      required int price,
      required int stock,
      required XFile image,
    });

class _AdminAddProductPage extends StatefulWidget {
  const _AdminAddProductPage({
    required this.categories,
    required this.onBack,
    required this.onCreateProduct,
  });

  final List<Map<String, dynamic>> categories;
  final VoidCallback onBack;
  final _CreateProductCallback onCreateProduct;

  @override
  State<_AdminAddProductPage> createState() => _AdminAddProductPageState();
}

class _AdminAddProductPageState extends State<_AdminAddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  XFile? _image;
  Widget? _imagePreview;
  int? _categoryId;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        throw StateError('Ukuran gambar maksimal 5 MB.');
      }
      if (mounted) {
        setState(() {
          _image = image;
          _imagePreview = Image.memory(bytes, fit: BoxFit.cover);
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memilih gambar: $error')));
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final image = _image;
    if (image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih gambar produk terlebih dahulu.')),
      );
      return;
    }
    final categoryId = _categoryId;
    if (categoryId == null) return;

    setState(() => _submitting = true);
    try {
      await widget.onCreateProduct(
        categoryId: categoryId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: int.parse(_priceController.text.trim()),
        stock: int.parse(_stockController.text.trim()),
        image: image,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambahkan produk: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  int? _parseCategoryId(Map<String, dynamic> category) =>
      int.tryParse(category['id_kategori']?.toString() ?? '');

  @override
  Widget build(BuildContext context) {
    final categoryItems = widget.categories
        .map((category) {
          final id = _parseCategoryId(category);
          if (id == null) return null;
          return DropdownMenuItem(
            value: id,
            child: Text(
              category['nama_kategori']?.toString() ?? 'Kategori',
              style: _textStyle(11, _ink),
            ),
          );
        })
        .whereType<DropdownMenuItem<int>>()
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          child: _PageHeading(
            title: 'Tambah produk',
            subtitle: 'Lengkapi detail produk baru',
            onBack: widget.onBack,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InkWell(
                        onTap: _submitting ? null : _pickImage,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          height: 190,
                          decoration: BoxDecoration(
                            color: _lavender,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: _line),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _image == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 38,
                                      color: _ink,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Pilih gambar produk',
                                      style: _textStyle(12, _ink, true),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Format gambar, maksimal 5 MB',
                                      style: _textStyle(10, _muted),
                                    ),
                                  ],
                                )
                              : Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Positioned.fill(child: _imagePreview!),
                                    Positioned(
                                      right: 10,
                                      bottom: 10,
                                      child: FilledButton.icon(
                                        onPressed: _submitting
                                            ? null
                                            : _pickImage,
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 16,
                                        ),
                                        label: const Text('Ganti gambar'),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: _ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _productInput(
                        controller: _nameController,
                        label: 'Nama produk',
                        hint: 'Contoh: Monstera Deliciosa',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Nama produk wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _categoryId,
                        items: categoryItems,
                        onChanged: categoryItems.isEmpty
                            ? null
                            : (value) => setState(() => _categoryId = value),
                        validator: (value) =>
                            value == null ? 'Pilih kategori produk.' : null,
                        decoration: _productInputDecoration(
                          'Kategori',
                          hint: categoryItems.isEmpty
                              ? 'Kategori belum tersedia'
                              : 'Pilih kategori',
                        ),
                      ),
                      const SizedBox(height: 12),
                      _productInput(
                        controller: _descriptionController,
                        label: 'Deskripsi',
                        hint: 'Jelaskan detail produk',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _productInput(
                              controller: _priceController,
                              label: 'Harga (Rp)',
                              hint: '75000',
                              keyboardType: TextInputType.number,
                              validator: _positiveNumberValidator('Harga'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _productInput(
                              controller: _stockController,
                              label: 'Stok',
                              hint: '10',
                              keyboardType: TextInputType.number,
                              validator: _positiveNumberValidator('Stok'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: _submitting || categoryItems.isEmpty
                              ? null
                              : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: _ink,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          icon: _submitting
                              ? const SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.add, size: 19),
                          label: Text(
                            _submitting ? 'Menyimpan...' : 'Simpan produk',
                            style: _textStyle(12, Colors.white, true),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String? Function(String?) _positiveNumberValidator(String label) {
    return (value) {
      final number = int.tryParse(value?.trim() ?? '');
      if (number == null || number < 1) {
        return '$label harus lebih dari 0.';
      }
      return null;
    };
  }

  Widget _productInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: _textStyle(11, _ink),
      decoration: _productInputDecoration(label, hint: hint),
    );
  }

  InputDecoration _productInputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: _textStyle(11, _muted),
      hintStyle: _textStyle(10, _muted),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _purple, width: 1.5),
      ),
    );
  }
}
