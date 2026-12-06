part of '../storefront.dart';

class _CheckoutPage extends StatefulWidget {
  const _CheckoutPage({
    required this.cart,
    required this.total,
    required this.addresses,
    required this.selectedAddressId,
    required this.submitting,
    required this.onSelectAddress,
    required this.onAddAddress,
    required this.onBack,
    required this.onPlaceOrder,
  });

  final List<_CartLine> cart;
  final int total;
  final List<Map<String, dynamic>> addresses;
  final int? selectedAddressId;
  final bool submitting;
  final ValueChanged<int> onSelectAddress;
  final VoidCallback onAddAddress;
  final VoidCallback onBack;
  final ValueChanged<String> onPlaceOrder;

  @override
  State<_CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<_CheckoutPage> {
  String _paymentMethod = 'Transfer bank';

  @override
  Widget build(BuildContext context) {
    final shipping = widget.cart.isEmpty ? 0 : _shippingFee;
    final grandTotal = widget.total + shipping;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: _PageHeading(title: 'Checkout', onBack: widget.onBack),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
            children: [
              _CheckoutSection(
                title: 'Alamat pengiriman',
                trailing: TextButton(
                  onPressed: widget.onAddAddress,
                  child: Text(
                    widget.addresses.isEmpty ? 'Tambah' : 'Atur',
                    style: _textStyle(10, _ink, true),
                  ),
                ),
                child: widget.addresses.isEmpty
                    ? Text(
                        'Tambahkan alamat sebelum membuat pesanan.',
                        style: _textStyle(10, _muted),
                      )
                    : RadioGroup<int>(
                        groupValue: widget.selectedAddressId,
                        onChanged: (id) {
                          if (id != null) widget.onSelectAddress(id);
                        },
                        child: Column(
                          children: [
                            for (final address in widget.addresses)
                              RadioListTile<int>(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                value: int.parse(
                                  address['id_alamat'].toString(),
                                ),
                                title: Text(
                                  address['nama_penerima']?.toString() ??
                                      'Penerima',
                                  style: _textStyle(11, _ink, true),
                                ),
                                subtitle: Text(
                                  '${address['no_telepon'] ?? ''}\n${address['alamat_lengkap'] ?? ''}',
                                  style: _textStyle(9, _muted),
                                ),
                                activeColor: _ink,
                              ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 11),
              _CheckoutSection(
                title: 'Ringkasan pesanan',
                child: Column(
                  children: [
                    for (final line in widget.cart)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${line.product.name}  x${line.quantity}',
                                style: _textStyle(10, _muted),
                              ),
                            ),
                            Text(
                              _rupiah(line.product.price * line.quantity),
                              style: _textStyle(10, _ink, true),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              _CheckoutSection(
                title: 'Metode pembayaran',
                child: Column(
                  children: [
                    _PaymentOption(
                      label: 'Transfer bank',
                      icon: Icons.account_balance_outlined,
                      selected: _paymentMethod == 'Transfer bank',
                      onTap: () =>
                          setState(() => _paymentMethod = 'Transfer bank'),
                    ),
                    const SizedBox(height: 7),
                    _PaymentOption(
                      label: 'E-wallet',
                      icon: Icons.account_balance_wallet_outlined,
                      selected: _paymentMethod == 'E-wallet',
                      onTap: () => setState(() => _paymentMethod = 'E-wallet'),
                    ),
                    const SizedBox(height: 7),
                    _PaymentOption(
                      label: 'Bayar di tempat',
                      icon: Icons.payments_outlined,
                      selected: _paymentMethod == 'Bayar di tempat',
                      onTap: () =>
                          setState(() => _paymentMethod = 'Bayar di tempat'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: _line)),
            boxShadow: _surfaceShadow,
          ),
          child: Column(
            children: [
              _PriceRow(label: 'Total pembayaran', amount: _rupiah(grandTotal)),
              const SizedBox(height: 11),
              _StickyAction(
                label: 'Checkout',
                price: _rupiah(grandTotal),
                onPressed: widget.submitting || widget.selectedAddressId == null
                    ? null
                    : () => widget.onPlaceOrder(_paymentMethod),
                horizontalPadding: 0,
              ),
              if (widget.submitting)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CheckoutSection extends StatelessWidget {
  const _CheckoutSection({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _surfaceDecoration(radius: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: _textStyle(12, _ink, true))),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _ink : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? _ink : _line),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: selected ? _lime : _ink),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                style: _textStyle(10, selected ? Colors.white : _ink, true),
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              size: 16,
              color: selected ? _lime : _muted,
            ),
          ],
        ),
      ),
    );
  }
}
