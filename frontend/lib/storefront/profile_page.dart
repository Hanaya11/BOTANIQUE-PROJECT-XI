part of '../storefront.dart';

class _ProfilePage extends StatefulWidget {
  const _ProfilePage({
    required this.user,
    required this.isAdmin,
    required this.onOpenOrders,
    required this.onEditProfile,
    required this.onLogout,
    required this.onManageAddresses,
  });

  final AuthUser user;
  final bool isAdmin;
  final VoidCallback onOpenOrders;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;
  final VoidCallback onManageAddresses;

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  final ImagePicker _imagePicker = ImagePicker();
  String? _photoData;
  bool _isPickingPhoto = false;

  String get _photoPreferenceKey => 'profile_photo_${widget.user.id}';

  @override
  void initState() {
    super.initState();
    _restoreProfilePhoto();
  }

  Future<void> _restoreProfilePhoto() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final photoData = preferences.getString(_photoPreferenceKey);
      if (photoData != null) {
        base64Decode(photoData);
        if (mounted) setState(() => _photoData = photoData);
      }
    } on FormatException {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_photoPreferenceKey);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat foto profil: $error')),
        );
      }
    }
  }

  Future<void> _pickProfilePhoto() async {
    if (_isPickingPhoto) return;
    setState(() => _isPickingPhoto = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 85,
      );
      if (picked == null) return;

      final photoBytes = await picked.readAsBytes();
      if (photoBytes.length > 512 * 1024) {
        throw StateError(
          'Ukuran foto terlalu besar. Pilih foto yang lebih kecil.',
        );
      }
      final photoData = base64Encode(photoBytes);

      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(_photoPreferenceKey, photoData);
      if (!saved) throw StateError('Foto profil gagal disimpan.');
      if (mounted) setState(() => _photoData = photoData);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan foto profil: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoData = _photoData;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const _PageHeading(title: 'Profile'),
              const SizedBox(height: 18),
              _ProfileIdentity(
                user: widget.user,
                photoData: photoData,
                isPickingPhoto: _isPickingPhoto,
                onChangePhoto: _pickProfilePhoto,
              ),
              const SizedBox(height: 24),
              Text('Akun', style: _textStyle(15, _ink, true)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: _surfaceDecoration(radius: 20),
                child: Column(
                  children: [
                    _ProfileMenuItem(
                      icon: Icons.person_outline_rounded,
                      title: 'Data diri',
                      subtitle: 'Atur informasi akun',
                      onTap: widget.onEditProfile,
                    ),
                    if (!widget.isAdmin) ...[
                      const _ProfileMenuDivider(),
                      _ProfileMenuItem(
                        icon: Icons.location_on_outlined,
                        title: 'Alamat tersimpan',
                        subtitle: 'Kelola alamat pengiriman',
                        onTap: widget.onManageAddresses,
                      ),
                    ],
                    const _ProfileMenuDivider(),
                    _ProfileMenuItem(
                      icon: Icons.receipt_long_outlined,
                      title: widget.isAdmin ? 'Semua pesanan' : 'Pesanan saya',
                      subtitle: widget.isAdmin
                          ? 'Lihat pesanan pelanggan'
                          : 'Lihat status dan riwayat pesanan',
                      onTap: widget.onOpenOrders,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: widget.onLogout,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFF3DADD)),
                    boxShadow: _surfaceShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F1),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          size: 19,
                          color: Color(0xFFB63D4A),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          'Logout',
                          style: _textStyle(14, const Color(0xFFB63D4A), true),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Color(0xFFB63D4A),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity({
    required this.user,
    required this.photoData,
    required this.isPickingPhoto,
    required this.onChangePhoto,
  });

  final AuthUser user;
  final String? photoData;
  final bool isPickingPhoto;
  final VoidCallback onChangePhoto;

  Widget _avatarFallback() => Container(
    color: _lavender,
    alignment: Alignment.center,
    child: const Icon(Icons.person_rounded, size: 54, color: _ink),
  );

  @override
  Widget build(BuildContext context) {
    final photoData = this.photoData;
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 104,
              height: 104,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: _purple,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: photoData == null
                    ? Image.asset(
                        'assets/img/profile_avatar.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _avatarFallback(),
                      )
                    : Image.memory(
                        base64Decode(photoData),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _avatarFallback(),
                      ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 3,
              child: Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: _lime,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: IconButton(
                  tooltip: 'Ganti foto profil',
                  padding: EdgeInsets.zero,
                  onPressed: isPickingPhoto ? null : onChangePhoto,
                  icon: isPickingPhoto
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _ink,
                          ),
                        )
                      : const Icon(Icons.edit_outlined, size: 14, color: _ink),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        Text(user.name, style: _textStyle(17, _ink, true)),
        const SizedBox(height: 3),
        Text(user.email, style: _textStyle(12, _muted)),
        if (user.role.toLowerCase() == 'admin') ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: _lavender,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('Admin', style: _textStyle(10, _ink, true)),
          ),
        ],
      ],
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _lavender,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 19, color: _ink),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _textStyle(13, _ink, true)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: _textStyle(11, _muted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _muted, size: 21),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuDivider extends StatelessWidget {
  const _ProfileMenuDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, indent: 49, color: _line);
  }
}
