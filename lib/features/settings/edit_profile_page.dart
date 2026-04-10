import 'package:fixit_app/data/models/user_model.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/l10n/app_localizations.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.userRepository});

  final UserRepository userRepository;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _name;
  late TextEditingController _email;
  late TextEditingController _bio;
  String? _spec;
  bool _loading = false;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = (context.read<AuthBloc>().state as AuthAuthenticated).user;
    _name = TextEditingController(text: user.fullName);
    _email = TextEditingController(text: user.email);
    _bio = TextEditingController(text: user.bio ?? '');
    _spec = user.specialization;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _bio.dispose();
    super.dispose();
  }

  List<DropdownMenuEntry<String>> _specEntries(AppLocalizations l10n) {
    return [
      DropdownMenuEntry(value: 'Plumber', label: l10n.specPlumber),
      DropdownMenuEntry(value: 'Electrician', label: l10n.specElectrician),
      DropdownMenuEntry(value: 'Carpenter', label: l10n.specCarpenter),
      DropdownMenuEntry(value: 'HVAC', label: l10n.specHvacTech),
      DropdownMenuEntry(value: 'Painter', label: l10n.specPainter),
      DropdownMenuEntry(value: 'General', label: l10n.specGeneral),
    ];
  }

  Future<void> _pickAndUploadImage() async {
    final x = await _picker.pickImage(source: ImageSource.gallery);
    if (x == null) return;

    setState(() => _loading = true);
    try {
      final url = await widget.userRepository.uploadProfileImage(x.path);
      if (url == null) throw 'Upload failed';

      final updatedUser = await widget.userRepository.updateProfileImageUrl(url);

      if (!mounted) return;
      context.read<AuthBloc>().add(AuthUserUpdated(updatedUser));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileUpdated)),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.errorMsg(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      final user = (context.read<AuthBloc>().state as AuthAuthenticated).user;

      final updatedUser = await widget.userRepository.updateProfile(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        bio: _bio.text.trim(),
        specialization: user.role == UserRole.technician ? _spec : null,
      );

      if (!mounted) return;
      context.read<AuthBloc>().add(AuthUserUpdated(updatedUser));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileUpdated)),
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.errorMsg(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = (context.watch<AuthBloc>().state as AuthAuthenticated).user;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: user.profileImage != null && user.profileImage!.startsWith('http')
                      ? NetworkImage(user.profileImage!)
                      : null,
                  child: user.profileImage == null ? const Icon(Icons.person, size: 50) : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    radius: 18,
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                      onPressed: _loading ? null : _pickAndUploadImage,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: l10n.fullName,
              prefixIcon: const Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l10n.email,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bio,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.bio,
              hintText: l10n.bioHint,
              prefixIcon: const Icon(Icons.info_outline),
            ),
          ),
          if (user.role == UserRole.technician) ...[
            const SizedBox(height: 16),
            DropdownMenu<String>(
              initialSelection: _spec,
              label: Text(l10n.specialization),
              expandedInsets: EdgeInsets.zero,
              dropdownMenuEntries: _specEntries(l10n),
              onSelected: (v) => setState(() => _spec = v),
            ),
          ],
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const LoadingShimmer.circular(size: 20)
                : Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }
}

