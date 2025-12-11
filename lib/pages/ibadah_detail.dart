import 'package:flutter/material.dart';
import 'ibadah_data.dart';
import '../widgets/topbar.dart';

class IbadahDetail extends StatefulWidget {
  final String ibadahId;
  const IbadahDetail({super.key, required this.ibadahId});

  @override
  State<IbadahDetail> createState() => _IbadahDetailState();
}

class _IbadahDetailState extends State<IbadahDetail> {
  Map<String, dynamic> ibadahData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadIbadahData();
  }

  void loadIbadahData() {
    final selectedIbadah = IbadahData.ibadahList
        .firstWhere((item) => item['id'] == widget.ibadahId);
    
    setState(() {
      ibadahData = selectedIbadah;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(showBack: true),
      backgroundColor: const Color(0xFFF7FAF8),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kotak 1: Title + Subtitle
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ibadahData['title'] ?? 'Loading...',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ibadahData['subtitle'] ?? '',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Kotak 2: Konten Steps (tanpa nomor tambahan)
                  if (ibadahData['content']?['steps'] != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),  // ✅ Diperbaiki: withAlpha(10)
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Langkah-langkah:',
                            style: TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2AB3A9),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...ibadahData['content']['steps'].map<Widget>((step) => 
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7FAF8),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                step,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                            )
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
