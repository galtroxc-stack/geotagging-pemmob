import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'report_screen.dart';
import 'auth_screens.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, String> userData; // nangkep data yang dikirim dari halaman login tadi
  
  const HomeScreen({super.key, required this.userData});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- VARIABEL UNTUK GEOTAG REALTIME ---
  String _alamatRealtime = "Sedang mencari lokasi GPS...";

  @override
  void initState() {
    super.initState();
    _ambilLokasiAwal(); // Otomatis nyari lokasi pas aplikasi dinyalain
  }

  Future<void> _ambilLokasiAwal() async {
    try {
      // A. CEK APAKAH LAYANAN GPS AKTIF
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _alamatRealtime = "GPS Mati. Aktifkan GPS Anda.");
        return;
      }

      // B. CEK DAN MINTA IZIN AKSES LOKASI HP
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _alamatRealtime = "Izin lokasi ditolak.");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _alamatRealtime = "Izin ditolak permanen di pengaturan.");
        return;
      }

      // C. JIKA IZIN AMAN, BARU AMBIL KOORDINAT
      Position posisi = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // D. TERJEMAHKAN KOORDINAT JADI ALAMAT
      List<Placemark> placemarks = await placemarkFromCoordinates(
        posisi.latitude, 
        posisi.longitude
      );

      Placemark tempat = placemarks[0];

      setState(() {
        // Gabungkan teks alamat secara aman
        _alamatRealtime = "${tempat.street}, ${tempat.subLocality}, ${tempat.locality}";
      });

    } catch (e) {
      setState(() {
        _alamatRealtime = "Gagal memuat alamat lokasi.";
      });
    }
  }

  // === FUNGSI BAGIAN PULL TO REFRESH DARI ATAS LAYAR ===
  Future<void> _handleRefresh() async {
    // 1. Cek dulu apakah GPS aktif pas layar ditarik kebawah
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    
    if (!serviceEnabled) {
      // Jika GPS mati, langsung jegat dengan Pop-up Dialog
      _tampilkanDialogGPSMati();
    } else {
      // Jika GPS hidup, ubah status text lalu refresh koordinat
      setState(() {
        _alamatRealtime = "Memperbarui lokasi...";
      });
      await _ambilLokasiAwal();
    }
  }
  
  String activeFilter = 'Semua'; // status awal filter laporan yang kepilih

  // data palsu buat nampilin daftar laporan di bawah
  final List<Map<String, dynamic>> seluruhLaporan = [
    {'title': 'Jalan Rusak', 'status': 'Diproses', 'date': '19 Mei 2022', 'hasDana': true},
    {'title': 'Jalan Rusak', 'status': 'Pending', 'date': '19 Mei 2022', 'hasDana': false},
    {'title': 'Jalan Rusak', 'status': 'Selesai', 'date': '19 Mei 2022', 'hasDana': true},
  ];

  // === FUNGSI POP-UP JIKA GPS BELUM NYALA ===
  void _tampilkanDialogGPSMati() {
    showDialog(
      context: context,
      barrierDismissible: false, // User wajib milih tombol, gabisa klik luar
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.location_off_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 10),
              Text('GPS Belum Aktif', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            'Layanan lokasi di HP Anda belum aktif. Silakan nyalakan GPS terlebih dahulu sebelum membuat laporan baru.',
            style: TextStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A64F2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                Navigator.pop(context); // Tutup dialog
                await Geolocator.openLocationSettings(); // Redirect otomatis ke setting GPS HP
                _ambilLokasiAwal(); // Segarkan ulang tracker di home sesudah balik dari pengaturan
              },
              child: const Text('Buka Pengaturan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  // === FUNGSI PINDAH HALAMAN DENGAN PENGECEKAN GPS ===
  Future<void> _navigateToAddReport(BuildContext context) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    
    if (!serviceEnabled) {
      _tampilkanDialogGPSMati();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddReportScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    //filter laporan sesuai status
    List<Map<String, dynamic>> filteredLaporan = seluruhLaporan.where((laporan) {
      if (activeFilter == 'Semua') return true;
      return laporan['status'] == activeFilter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(widget.userData['nama'] ?? 'User'),
              accountEmail: Text(widget.userData['email'] ?? 'user@email.com'),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Color(0xFF1A64F2)),
              ),
              decoration: const BoxDecoration(color: Color(0xFF1A64F2)),
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Color(0xFF1A64F2)),
              title: const Text('Edit Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfileScreen(userData: widget.userData)),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Keluar Akun', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A64F2),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, ${widget.userData['nama']}!', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('Warga ${widget.userData['domisili']}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, size: 28),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
        automaticallyImplyLeading: false,
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddReport(context),
        backgroundColor: const Color(0xFF10B981),
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.camera_alt, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      // === SEKARANG BODY DIBUNGKUS DENGAN REFRESH INDICATOR ===
      body: RefreshIndicator(
        onRefresh: _handleRefresh, // Memanggil fungsi pengecekan GPS & lokasi saat ditarik
        color: const Color(0xFF1A64F2), // Warna lingkaran loading
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          //physics dipaksa AlwaysScrollableScrollPhysics agar layar bisa ditarik meskipun kontennya masih sedikit
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 80.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Status Geo Tracker', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.my_location, color: Color(0xFF1A64F2)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Lokasi Anda Saat Ini', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: 2),
                          Text(
                            _alamatRealtime,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                    // === TOMBOL REFRESH IKON SUDAH DIHAPUS DARI SINI ===
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Riwayat Laporan Anda', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCounterCard('3', 'Semua'),
                  _buildCounterCard('1', 'Proses'),
                  _buildCounterCard('1', 'Selesai'),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: ['Semua', 'Pending', 'Diproses', 'Selesai'].map((status) {
                  bool isSelected = activeFilter == status;
                  return GestureDetector(
                    onTap: () => setState(() => activeFilter = status),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF1A64F2) : Colors.grey,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Divider(height: 24),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredLaporan.length,
                itemBuilder: (context, index) {
                  final item = filteredLaporan[index];
                  return _buildReportItem(item);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCounterCard(String count, String title) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.28,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(count, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A64F2))),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildReportItem(Map<String, dynamic> item) {
    Color statusColor = const Color(0xFF1A64F2);
    if (item['status'] == 'Pending') statusColor = Colors.red;
    if (item['status'] == 'Selesai') statusColor = const Color(0xFF10B981);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(12)),
                child: Text(item['status'], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Lubang besar di tengah jalan raya sangat membahayakan pengendara motor.',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          
          if (item['hasDana'] && item['status'] == 'Selesai') ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(6)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.account_balance, size: 14, color: Color(0xFF10B981)),
                      SizedBox(width: 4),
                      Text('Transparansi Dana Hibah', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Dana turun:\nPenerima dana:', style: TextStyle(fontSize: 9, color: Colors.grey)),
                      Text('Rp 4.500.000\nCV Iis Goreng', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold), textAlign: TextAlign.end),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: const [
              Icon(Icons.location_on, size: 12, color: Colors.grey),
              SizedBox(width: 4),
              Text('Indonesia, Jawa Barat, Bandung', style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Text('Dilaporkan pada: ${item['date']}',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey)
                ),
            ],
          ),
        ],
      ),
    );
  }
}