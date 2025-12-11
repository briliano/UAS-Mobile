import 'package:flutter/material.dart';
import 'ibadah_data.dart';           // ✅ SAME FOLDER
import 'ibadah_detail.dart';         // ✅ SAME FOLDER  
import '../widgets/topbar.dart';     // ✅ PARENT FOLDER

class PanduanIbadahPage extends StatefulWidget {
  const PanduanIbadahPage({super.key});

  @override
  State<PanduanIbadahPage> createState() => _PanduanIbadahPageState();
}

class _PanduanIbadahPageState extends State<PanduanIbadahPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> filteredIbadahList = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    filteredIbadahList = IbadahData.ibadahList;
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
        filteredIbadahList = IbadahData.ibadahList;
        _isSearching = false;
      } else {
        filteredIbadahList = IbadahData.ibadahList.where((ibadah) {
          return ibadah['title'].toString().toLowerCase().contains(query) ||
                 ibadah['subtitle'].toString().toLowerCase().contains(query);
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
              'Panduan Ibadah',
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
                  hintText: 'Cari ibadah...',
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
            if (_isSearching && filteredIbadahList.isEmpty)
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
              ...filteredIbadahList.map((ibadah) => _buildIbadahItem(context, ibadah)),
          ],
        ),
      ),
    );
  }

  Widget _buildIbadahItem(BuildContext context, Map<String, dynamic> ibadah) {
    IconData iconData = _getIconData(ibadah['icon']);
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => IbadahDetail(ibadahId: ibadah['id']),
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
                    ibadah['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  Text(
                    ibadah['subtitle'],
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

  IconData _getIconData(String? iconName) {
    switch (iconName) {
      case 'Icons.mosque':
        return Icons.mosque;
      case 'Icons.water_drop':
        return Icons.water_drop;
      case 'Icons.shower':
        return Icons.shower;
      case 'Icons.panorama_fish_eye':
        return Icons.panorama_fish_eye;
      case 'Icons.cleaning_services':
        return Icons.cleaning_services;
      default:
        return Icons.help_outline;
    }
  }
}
