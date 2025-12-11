import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/topbar.dart';

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  int _counter = 0;
  final int _maxCounter = 1000;
  String _currentTime = "";
  String _islamicDate = "";
  String _selectedDzikir = "سُبْحَانَ اللهِ";
  Timer? _timer;

  final List<String> dzikirList = [
    "سُبْحَانَ اللهِ",   
    "الْـحَمْدُ لِلّٰهِ",  
    "اللّٰهُ أَكْبَرُ",    
  ];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  /// ✅ FIXED: Load urutan yang benar
  Future<void> _initializeData() async {
    await _loadSavedData();  // Load storage DULU
    if (mounted) {
      _startClock();
      setState(() {
        _islamicDate = _getIslamicDate();
      });
    }
  }

  void _startClock() {
    _currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
        });
      }
    });
  }

  String _getIslamicDate() {
    final now = DateTime.now();
    final hijriYear = now.year - 579;
    return "Tanggal ${now.day} / Bulan ${now.month} / Tahun $hijriYear H";
  }

  /// ✅ FIXED: Load dengan urutan BENAR
  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Load dzikir terakhir TERLEBIH DAHULU
    String? savedDzikir = prefs.getString('selected_dzikir');
    if (savedDzikir != null && dzikirList.contains(savedDzikir)) {
      _selectedDzikir = savedDzikir;
    }
    
    // 2. BARU load counter untuk dzikir YANG UDAH DIPILIH
    _counter = prefs.getInt('counter_${_selectedDzikir}') ?? 0;
    
    if (mounted) setState(() {});
  }

  /// ✅ FIXED: Save dengan key yang BENAR
  Future<void> _saveCounter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('counter_${_selectedDzikir}', _counter);
    await prefs.setString('selected_dzikir', _selectedDzikir);
  }

  /// ✅ FIXED: Ganti dzikir dengan load counter baru
  Future<void> _onDzikirChanged(String? newDzikir) async {
    if (newDzikir != null && newDzikir != _selectedDzikir) {
      // Save counter lama
      await _saveCounter();
      
      // Load counter baru
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() {
          _selectedDzikir = newDzikir;
          _counter = prefs.getInt('counter_${newDzikir}') ?? 0;
        });
        await prefs.setString('selected_dzikir', newDzikir);
      }
    }
  }

  void _incrementCounter() {
    HapticFeedback.vibrate();
    if (mounted) {
      setState(() {
        if (_counter < _maxCounter) _counter++;
      });
      _saveCounter();
    }
  }

  void _resetCounter() {
    HapticFeedback.selectionClick();
    if (mounted) {
      setState(() {
        _counter = 0;
      });
      _saveCounter();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveCounter();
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
          children: [
            const Text(
              'Tasbih Digital',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 32),

            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 8)],
              ),
              child: Text(_islamicDate, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 24),

            Text(
              _currentTime,
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 40),

            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 8)],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedDzikir,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  items: dzikirList.map((dzikir) => DropdownMenuItem(
                    value: dzikir,
                    child: SizedBox(
                      width: 220,
                      child: Text(dzikir, style: const TextStyle(fontSize: 22, fontFamily: 'Amiri')),
                    ),
                  )).toList(),
                  onChanged: _onDzikirChanged,
                ),
              ),
            ),
            const SizedBox(height: 48),

            Column(
              children: [
                Text(
                  '$_counter',
                  style: const TextStyle(fontSize: 140, fontWeight: FontWeight.bold, color: Colors.black, height: 1.0),
                ),
                Text('/ $_maxCounter', style: TextStyle(fontSize: 24, color: Colors.grey[600])),
              ],
            ),
            const SizedBox(height: 48),

            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.teal.shade400, Colors.teal.shade700], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.teal.withValues(alpha: 0.4), blurRadius: 25, offset: const Offset(0, 10))],
                  ),
                ),
                Positioned(
                  top: 20,
                  left: 20,
                  right: 20,
                  child: GestureDetector(
                    onTap: _incrementCounter,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.fingerprint_rounded, size: 50, color: Colors.teal),
                    ),
                  ),
                ),
                Positioned(
                  right: -8,
                  bottom: -8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.teal.shade500, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: _resetCounter,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 8)],
                  ),
                  child: const Icon(Icons.refresh_rounded, color: Color(0xFF757575), size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
