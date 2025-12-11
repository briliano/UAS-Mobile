import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'ibadah_data.dart';
import 'sholawat_data.dart';
import 'ibadah_detail.dart';
import 'sholawat_detail.dart';
import 'taubat_data.dart';        // ✅ TAMBAH IMPORT
import 'taubat_list.dart';       // ✅ TAMBAH IMPORT
import 'taubat_detail.dart';     // ✅ TAMBAH IMPORT
import '../widgets/topbar.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Prayer time state (tidak berubah)
  Map<String, String>? prayerTimes;
  String nextPrayer = 'Loading...';
  String nextPrayerTime = '--:--';
  String countdown = '00:00:00';
  bool isLoadingPrayer = true;
  Timer? _prayerTimer;
  String? latitude, longitude;

  @override
  void initState() {
    super.initState();
    _initPrayerTimes();
    _startPrayerTimer();
  }

  // Semua method prayer time (tidak berubah sama sekali)
  Future<void> _initPrayerTimes() async {
    await _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() => isLoadingPrayer = true);

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      latitude = position.latitude.toStringAsFixed(6);
      longitude = position.longitude.toStringAsFixed(6);

      await _fetchPrayerTimes(
        double.parse(latitude!), 
        double.parse(longitude!)
      );
    } catch (e) {
      await _fetchPrayerTimes(-6.2088, 106.8456);
    }
  }

  Future<void> _fetchPrayerTimes(double lat, double lng) async {
    try {
      final now = DateTime.now();
      final dateStr = '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
      
      final url = Uri.parse(
        'http://api.aladhan.com/v1/timings/$dateStr?latitude=$lat&longitude=$lng&method=4'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final timings = data['data']['timings'];
        
        if (mounted) {
          setState(() {
            prayerTimes = {
              'Subuh': _formatTime(timings['Fajr']),
              'Dzuhur': _formatTime(timings['Dhuhr']),
              'Ashar': _formatTime(timings['Asr']),
              'Maghrib': _formatTime(timings['Maghrib']),
              'Isya': _formatTime(timings['Isha']),
            };
            isLoadingPrayer = false;
            _updateNextPrayer();
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoadingPrayer = false);
    }
  }

  String _formatTime(String time24) {
    List<String> parts = time24.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].substring(0, 2)}';
    }
    return time24;
  }

  void _updateNextPrayer() {
    if (prayerTimes == null) return;
    
    final now = DateTime.now();
    final prayerOrder = ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];
    
    DateTime? nextTime;
    String nextPrayerName = '';
    
    for (String prayer in prayerOrder) {
      if (prayerTimes!.containsKey(prayer)) {
        final timeParts = prayerTimes![prayer]!.split(':');
        final prayerTime = DateTime(
          now.year, now.month, now.day,
          int.parse(timeParts[0]), int.parse(timeParts[1])
        );
        
        if (prayerTime.isAfter(now)) {
          nextTime = prayerTime;
          nextPrayerName = prayer;
          nextPrayerTime = prayerTimes![prayer]!;
          break;
        }
      }
    }
    
    if (nextTime == null) {
      final subuhParts = prayerTimes!['Subuh']!.split(':');
      nextTime = DateTime(
        now.year, now.month, now.day + 1,
        int.parse(subuhParts[0]), int.parse(subuhParts[1])
      );
      nextPrayerName = 'Subuh';
      nextPrayerTime = prayerTimes!['Subuh']!;
    }
    
    if (mounted) {
      setState(() => nextPrayer = nextPrayerName);
    }
    
    final diff = nextTime.difference(now);
    if (mounted) {
      setState(() {
        countdown = '${diff.inHours.toString().padLeft(2, '0')}:'
            '${(diff.inMinutes % 60).toString().padLeft(2, '0')}:'
            '${diff.inSeconds.toString().padLeft(2, '0')}';
      });
    }
  }

  void _startPrayerTimer() {
    _prayerTimer?.cancel();
    _prayerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateNextPrayer();
    });
  }

  @override
  void dispose() {
    _prayerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(),
      body: RefreshIndicator(
        onRefresh: _getCurrentLocation,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner Sholat (TIDAK BERUBAH)
              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2AB3A9), Color(0xFF66D2C5)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '⏰ Sholat Selanjutnya',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.mosque, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isLoadingPrayer ? 'Loading...' : nextPrayer,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                isLoadingPrayer ? '' : nextPrayerTime,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              countdown,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Sisa waktu',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _getCurrentLocation,
                        icon: const Icon(Icons.refresh, size: 18, color: Colors.white),
                        label: const Text('Update', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),

              // Panduan Ibadah (TIDAK BERUBAH)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Panduan Ibadah',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/panduan'),
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 110,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ...IbadahData.ibadahList.map((ibadah) => Row(
                      children: [
                        _HorizontalCard(
                          title: ibadah['title'],
                          subtitle: ibadah['subtitle'],
                          icon: _getIconData(ibadah['icon']),
                          bgColor: const Color(0xFFE7F9F4),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => IbadahDetail(ibadahId: ibadah['id']),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Sholawat & Dzikir (TIDAK BERUBAH)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sholawat & Dzikir',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/dzikir'),
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 110,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ...SholawatData.sholawatList.map((sholawat) => Row(
                      children: [
                        _HorizontalCard(
                          title: sholawat['title'],
                          subtitle: sholawat['subtitle'],
                          icon: _getSholawatIcon(sholawat['icon']),
                          bgColor: Colors.white,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SholawatDetail(sholawatId: sholawat['id']),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ✅ RUANG TAUBAT (PENGGANTI HARI BESAR - HORIZONTAL SCROLL)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Ruang Taubat',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TaubatListPage(),
                      ),
                    ),
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 110, // Sama tinggi dengan yang lain
                child: ListView(
                  scrollDirection: Axis.horizontal, // ✅ SCROLL KE SAMPING
                  children: [
                    ...TaubatData.taubatList.map((taubat) => Row(
                      children: [
                        _HorizontalCard(
                          title: taubat['title'],
                          subtitle: taubat['subtitle'],
                          icon: _getTaubatIcon(taubat['icon']),
                          bgColor: const Color(0xFFFFF7EA), // Krem
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TaubatDetail(taubatId: taubat['id']),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              const Center(
                child: Text('v1.0.0 © 2025 Aplikasi Taubat',
                    style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Colors.teal.shade700,
        unselectedItemColor: Colors.black45,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/sholat');
          if (index == 2) Navigator.pushNamed(context, '/panduan');
          if (index == 3) Navigator.pushNamed(context, '/dzikir');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.mosque_outlined), label: 'Sholat'),
          BottomNavigationBarItem(icon: Icon(Icons.book_outlined), label: 'Panduan'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Dzikir'),
        ],
      ),
    );
  }

  // ✅ METHOD BARU UNTUK TAUBAT ICON
  IconData _getTaubatIcon(String? iconName) {
  switch (iconName) {
    case 'Icons.heart_broken':
      return Icons.heart_broken; // Inabah
    case 'Icons.arrow_upward':
      return Icons.arrow_upward; // Aubah
    case 'Icons.favorite':
      return Icons.favorite; // Taubat Nasuha
    case 'Icons.warning':
      return Icons.warning; // Taubat Wajib
    case 'Icons.star':
      return Icons.star; // Taubat Mustahab
    case 'Icons.all_inclusive':
      return Icons.all_inclusive; // Taubat Mutlak
    case 'Icons.lock':
      return Icons.lock; // Taubat Muqayyad
    case 'Icons.directions_run':
      return Icons.directions_run; // Firar
    case 'Icons.people':
      return Icons.people; // Taubat Awam
    default:
      return Icons.help_outline;
  }
}

}

// _HorizontalCard (TIDAK BERUBAH - tetap width: 200 untuk horizontal scroll)
class _HorizontalCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color bgColor;
  final VoidCallback? onTap;

  const _HorizontalCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bgColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.teal),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

IconData _getIconData(String? iconName) {
  switch (iconName) {
    case 'Icons.mosque': return Icons.mosque;
    case 'Icons.water_drop': return Icons.water_drop;
    case 'Icons.shower': return Icons.shower;
    case 'Icons.panorama_fish_eye': return Icons.panorama_fish_eye;
    case 'Icons.cleaning_services': return Icons.cleaning_services;
    default: return Icons.help_outline;
  }
}

IconData _getSholawatIcon(String? iconName) {
  switch (iconName) {
    case 'Icons.music_note': return Icons.music_note;
    case 'Icons.audiotrack': return Icons.audiotrack;
    case 'Icons.favorite': return Icons.favorite;
    default: return Icons.music_note;
  }
}
