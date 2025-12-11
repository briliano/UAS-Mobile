import 'package:flutter/material.dart';
import 'sholawat_data.dart';
import 'sholawat_detail.dart';
import 'tasbih_page.dart';
import '../widgets/topbar.dart';

class SholawatDzikirPage extends StatefulWidget {
  const SholawatDzikirPage({super.key});

  @override
  State<SholawatDzikirPage> createState() => _SholawatDzikirPageState();
}

class _SholawatDzikirPageState extends State<SholawatDzikirPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> filteredSholawatList = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    filteredSholawatList = SholawatData.sholawatList;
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
        filteredSholawatList = SholawatData.sholawatList;
        _isSearching = false;
      } else {
        filteredSholawatList = SholawatData.sholawatList.where((sholawat) {
          return sholawat['title'].toString().toLowerCase().contains(query) ||
                 sholawat['subtitle'].toString().toLowerCase().contains(query);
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
              'Sholawat & Dzikir',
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
                  hintText: 'Cari sholawat & dzikir...',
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

            // Dzikir Card (selalu tampil di atas)
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TasbihPage(),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.teal,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.fingerprint_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Dzikir',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.teal),
                  ],
                ),
              ),
            ),

            // Hasil Pencarian atau List Lengkap Sholawat
            if (_isSearching && filteredSholawatList.isEmpty)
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
              ...filteredSholawatList.map((sholawat) => _buildSholawatItem(context, sholawat)),
          ],
        ),
      ),
    );
  }

  Widget _buildSholawatItem(BuildContext context, Map<String, dynamic> sholawat) {
    IconData iconData = _getIconData(sholawat['icon']);
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SholawatDetail(sholawatId: sholawat['id']),
          ),
        );
      },
      child: Container(
        width: double.infinity,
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
                    sholawat['title'],
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  Text(
                    sholawat['subtitle'],
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.teal),
          ],
        ),
      ),
    );
  }

  IconData _getIconData(String? iconName) {
    switch (iconName) {
      case 'Icons.music_note':
        return Icons.music_note;
      case 'Icons.audiotrack':
        return Icons.audiotrack;
      case 'Icons.favorite':
        return Icons.favorite;
      default:
        return Icons.music_note;
    }
  }
}
