import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, String> userData; // minta dikirimin data user pas panggil halaman ini
  const ProfileScreen({super.key, required this.userData});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isEditing = false; // ini variabel saklar buat nentuin lagi mode edit atau cuma baca aja

  // nyiapin controller buat masing-masing kolom teks formnya
  late TextEditingController _nameController;
  late TextEditingController _nikController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  @override
  void initState() { // pas halaman pertama ngerender, isi formnya langsung diisi sama data bawaan
    super.initState();
    _nameController = TextEditingController(text: widget.userData['nama']);
    _nikController = TextEditingController(text: widget.userData['nik']);
    _phoneController = TextEditingController(text: widget.userData['phone']);
    _addressController = TextEditingController(text: widget.userData['address']);
  }

  @override
  void dispose() { //buat buang controller yang udah dipake pas halaman ini ditutup
    _nameController.dispose();
    _nikController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
  
  void _toggleEdit() {
    //buat ngerefresh tampilan kalau ada variabel yang berubah nilainya
    setState(() {
      if (isEditing) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui'), backgroundColor: Color(0xFF10B981)),
        );
      }
      isEditing = !isEditing;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A64F2),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Profile Saya', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Center(
              child: CircleAvatar(
                radius: 45,
                backgroundColor: Color(0xFF1A64F2),
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            Text(_nameController.text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(widget.userData['email'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 32),
            
            
            _buildProfileField(Icons.person_outline, 'Nama Lengkap', _nameController),
            _buildProfileField(Icons.badge_outlined, 'NIK / No. Identitas', _nikController),
            _buildProfileField(Icons.phone_outlined, 'Nomor Telepon', _phoneController),
            _buildProfileField(Icons.location_city_outlined, 'Tempat / Tinggal', _addressController),
            
            const SizedBox(height: 32),
            SizedBox(
              width: 160,
              height: 40,
              child: ElevatedButton(
                onPressed: _toggleEdit, // kalau dipencet, lari ke fungsi ganti mode edit
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEditing ? const Color(0xFF10B981) : const Color(0xFF1A64F2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isEditing ? Icons.check : Icons.edit_note, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      isEditing ? 'Simpan' : 'EDIT PROFILE',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // fungsi buat bikin barisan inputan profile bareng sama icon di sebelah kirinya
  Widget _buildProfileField(IconData icon, String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(icon, color: const Color(0xFF1A64F2), size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: isEditing, // inputannya cuma bisa diketik kalau saklar isEditing nyala (true)
              style: const TextStyle(fontSize: 16, color: Colors.black),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                contentPadding: const EdgeInsets.only(bottom: 4),
                suffixIcon: isEditing ? const Icon(Icons.edit, size: 16, color: Colors.grey) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}