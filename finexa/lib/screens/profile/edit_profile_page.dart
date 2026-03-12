// Improved UI for EditProfilePage. Logic preserved.
import 'dart:io';
import 'package:finexa/models/profile_model.dart';
import 'package:finexa/providers/profile_provider.dart';
import 'package:finexa/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileModel? profile;
  const EditProfilePage({super.key, this.profile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _name = TextEditingController();
  final _budget = TextEditingController();
  final _about = TextEditingController();
  File? _imageFile;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.profile != null) {
      _name.text = widget.profile!.name;
      _budget.text = widget.profile!.monthlyBudget.toString();
      _about.text = widget.profile!.about ?? "";
    }
  }

  Future<void> _pickImage() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
    );
    if (x != null) {
      setState(() => _imageFile = File(x.path));
    }
  }

  ImageProvider? _buildAvatarImage(BuildContext context) {
    final prov = Provider.of<ProfileProvider>(context);
    final prof = prov.profile;

    if (_imageFile != null) return FileImage(_imageFile!);
    if (prof?.photoUrl != null && prof!.photoUrl!.isNotEmpty) {
      return NetworkImage(prof.photoUrl!);
    }
    return null;
  }

  Future<void> _save() async {
    setState(() => _loading = true);

    final uid = AuthService.instance.currentUser!.uid;
    final now = DateTime.now();
    final prov = Provider.of<ProfileProvider>(context, listen: false);

    String? photoUrl = prov.profile?.photoUrl;

    if (_imageFile != null) {
      photoUrl = await prov.uploadPhotoAndGetUrl(uid, _imageFile!);
    }

    final newProfile = ProfileModel(
      id: uid,
      name: _name.text.trim(),
      email: AuthService.instance.currentUser!.email ?? '',
      photoUrl: photoUrl,
      about: _about.text.trim(),
      monthlyBudget: double.tryParse(_budget.text) ?? 0,
      spentThisMonth: widget.profile?.spentThisMonth ?? 0,
      createdAt: widget.profile?.createdAt ?? now,
      updatedAt: now,
    );

    await prov.saveProfile(uid, newProfile);

    setState(() => _loading = false);
    if (mounted) Navigator.pop(context);
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text("Edit Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _buildAvatarImage(context),
                    backgroundColor: Colors.grey.shade200,
                    child: (_imageFile == null && Provider.of<ProfileProvider>(context).profile?.photoUrl == null)
                        ? const Icon(Icons.person, size: 50, color: Colors.grey)
                        : null,
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xff2ECC71),
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _buildTextField(label: "Full Name", controller: _name),
            const SizedBox(height: 18),

            _buildTextField(label: "Monthly Budget", controller: _budget, keyboardType: TextInputType.number),
            const SizedBox(height: 18),

            _buildTextField(label: "About", controller: _about, maxLines: 4),
            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff2ECC71),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}