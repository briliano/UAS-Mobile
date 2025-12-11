import 'package:flutter/material.dart';
import 'taubat_data.dart';
import 'taubat_detail.dart';
import '../widgets/topbar.dart';

class TaubatListPage extends StatefulWidget {
  const TaubatListPage({super.key});

  @override
  State<TaubatListPage> createState() => _TaubatListPageState();
}

class _TaubatListPageState extends State<TaubatListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> filteredTaubatList = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    filteredTaubatList = TaubatData.taubatList;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredTaubatList = TaubatData.taubatList;
        _isSearching = false;
      } else {
        filteredTaubatList = TaubatData.taubatList.where((taubat) {
          return taubat['title'].toString().toLowerCase().contains(query) ||
                 taubat['subtitle'].toString().toLowerCase().contains(query);
        }).toList();
        _isSearching = true;
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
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
            const Text(
              'Ruang Taubat',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar
            Container(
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
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari materi taubat...',
                  prefixIcon: const Icon(Icons.search, color: Colors.teal),
                  suffixIcon: _isSearching
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.teal),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.teal.shade50,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Hasil Pencarian atau List Lengkap
            if (_isSearching && filteredTaubatList.isEmpty)
              Center(
                child: Column(
                  children: [
                    const Icon(Icons.search_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 8),
                    Text(
                      'Tidak ada hasil',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filteredTaubatList.map((taubat) => _buildTaubatItem(context, taubat)),
          ],
        ),
      ),
    );
  }

  Widget _buildTaubatItem(BuildContext context, Map<String, dynamic> taubat) {
    IconData iconData = _getTaubatIcon(taubat['icon']);
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaubatDetail(taubatId: taubat['id']),
          ),
        );
      },
      child: Container(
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
              child: Icon(iconData, color: Colors.teal),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    taubat['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  Text(
                    taubat['subtitle'],
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: Colors.teal,
            ),
          ],
        ),
      ),
    );
  }

IconData _getTaubatIcon(String? iconName) {
  switch (iconName) {
    case 'Icons.heart_broken':
      return Icons.heart_broken; // Inabah - hati yang hancur
    case 'Icons.arrow_upward':
      return Icons.arrow_upward; // Aubah - kembali ke atas (Allah)
    case 'Icons.favorite':
      return Icons.favorite; // Taubat Nasuha - taubat sempurna (terfavorit)
    case 'Icons.warning':
      return Icons.warning; // Taubat Wajib - peringatan wajib
    case 'Icons.star':
      return Icons.star; // Taubat Mustahab - sunnah (berbintang)
    case 'Icons.all_inclusive':
      return Icons.all_inclusive; // Taubat Mutlak - semua dosa
    case 'Icons.lock':
      return Icons.lock; // Taubat Muqayyad - terkunci pada dosa spesifik
    case 'Icons.run':
      return Icons.directions_run; // Firar - lari cepat dari dosa
    case 'Icons.people':
      return Icons.people; // Taubat Awam - untuk orang biasa
    default:
      return Icons.help_outline;
  }
}

}
