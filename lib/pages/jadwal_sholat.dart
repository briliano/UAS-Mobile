import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../widgets/topbar.dart';

class JadwalSholatPage extends StatefulWidget {
  const JadwalSholatPage({super.key});

  @override
  State<JadwalSholatPage> createState() => _JadwalSholatPageState();
}

class _JadwalSholatPageState extends State<JadwalSholatPage> {
  String? kecamatan, kota, latitude, longitude;
  bool isLoading = false;
  String? errorMessage;
  Map<String, String>? prayerTimes;
  String countdown = '00:00:00';
  String nextPrayer = 'Loading...';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initLocation();
    _startPrayerTimer();
  }

  Future<void> _initLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => errorMessage = 'GPS tidak aktif');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() => errorMessage = 'Izin lokasi ditolak permanen');
      return;
    }

    await _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // ✅ Simpan latitude & longitude dari GPS
      latitude = position.latitude.toStringAsFixed(6);
      longitude = position.longitude.toStringAsFixed(6);

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        kecamatan = place.subLocality ?? 'Tidak diketahui';
        kota = place.subAdministrativeArea ?? 'Tidak diketahui';
      }

      // ✅ API Aladhan dengan tanggal hari ini + GPS coords
      await _fetchAladhanPrayerTimes(
        double.parse(latitude!), 
        double.parse(longitude!)
      );
      
      if (mounted) {
        setState(() => isLoading = false);
        _updateCountdown();
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Gagal mendapatkan lokasi: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _fetchAladhanPrayerTimes(double lat, double lng) async {
    try {
      // ✅ Format: DD-MM-YYYY dari attachment + GPS coords
      final now = DateTime.now();
      final dateStr = '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
      
      final url = Uri.parse(
        'http://api.aladhan.com/v1/timings/$dateStr?latitude=$lat&longitude=$lng&method=4'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // ✅ Parse dari attachment response structure
        final timings = data['data']['timings'];
        
        setState(() {
          prayerTimes = {
            'Subuh': _formatTime(timings['Fajr']),
            'Dzuhur': _formatTime(timings['Dhuhr']),
            'Ashar': _formatTime(timings['Asr']),
            'Maghrib': _formatTime(timings['Maghrib']),
            'Isya': _formatTime(timings['Isha']),
          };
        });
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'API gagal: $e';
      });
    }
  }

  String _formatTime(String time24) {
    List<String> parts = time24.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].substring(0, 2)}';
    }
    return time24;
  }

  void _updateCountdown() {
    if (prayerTimes == null || !mounted) return;
    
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
          break;
        }
      }
    }
    
    if (nextTime == null) {
      final tomorrowSubuhParts = prayerTimes!['Subuh']!.split(':');
      nextTime = DateTime(
        now.year, now.month, now.day + 1,
        int.parse(tomorrowSubuhParts[0]), int.parse(tomorrowSubuhParts[1])
      );
      nextPrayerName = 'Subuh';
    }
    
    final diff = nextTime.difference(now);
    if (mounted) {
      setState(() {
        countdown = '${diff.inHours.toString().padLeft(2, '0')}:'
            '${(diff.inMinutes % 60).toString().padLeft(2, '0')}:'
            '${diff.inSeconds.toString().padLeft(2, '0')}';
        nextPrayer = nextPrayerName;
      });
    }
  }

  void _startPrayerTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) => _updateCountdown());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(showBack: true),
      backgroundColor: const Color(0xFFF7FAF8),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header dengan lokasi + GPS coords
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .04),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: Colors.teal, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLoading 
                              ? 'Mendapatkan lokasi...' 
                              : errorMessage != null 
                                  ? errorMessage! 
                                  : '$kecamatan, $kota',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (!isLoading && errorMessage == null && latitude != null)
                          Text('Lat: $latitude° | Lng: $longitude°',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  if (!isLoading && errorMessage == null)
                    IconButton(
                      onPressed: _getCurrentLocation,
                      icon: const Icon(Icons.refresh, color: Colors.teal),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Countdown banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2AB3A9), Color(0xFF66D2C5)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.timer, color: Colors.white, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    'Sholat Selanjutnya: $nextPrayer',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    countdown,
                    style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Jadwal Sholat Hari Ini',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (prayerTimes != null) ...[
              _buildSholatItem('Subuh', prayerTimes!['Subuh']!, Icons.bedtime),
              _buildSholatItem('Dzuhur', prayerTimes!['Dzuhur']!, Icons.wb_sunny),
              _buildSholatItem('Ashar', prayerTimes!['Ashar']!, Icons.light_mode),
              _buildSholatItem('Maghrib', prayerTimes!['Maghrib']!, Icons.visibility),
              _buildSholatItem('Isya', prayerTimes!['Isya']!, Icons.nights_stay),
            ] else if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (errorMessage != null)
              Center(
                child: Column(
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 64),
                    const SizedBox(height: 12),
                    Text(errorMessage!, style: TextStyle(color: Colors.red)),
                    ElevatedButton(
                      onPressed: _getCurrentLocation,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSholatItem(String title, String waktu, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.teal),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                waktu,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.teal),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.teal),
            ],
          ),
        ],
      ),
    );
  }
}
