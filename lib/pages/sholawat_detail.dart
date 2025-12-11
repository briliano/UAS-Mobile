import 'package:flutter/material.dart';
import 'sholawat_data.dart';
import '../widgets/topbar.dart';

class SholawatDetail extends StatefulWidget {
  final String sholawatId;
  const SholawatDetail({super.key, required this.sholawatId});

  @override
  State<SholawatDetail> createState() => _SholawatDetailState();
}

class _SholawatDetailState extends State<SholawatDetail> {
  Map<String, dynamic> detailData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDetailData();
  }

  void loadDetailData() {
    final selectedSholawat = SholawatData.sholawatList
        .firstWhere((item) => item['id'] == widget.sholawatId);
    
    setState(() {
      detailData = selectedSholawat['content'] ?? {};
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
                        const Icon(Icons.music_note, color: Colors.white, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          detailData['title'] ?? 'Loading...',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Arab
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.language, size: 18, color: Colors.orange),
                              ),
                              const SizedBox(width: 10),
                              const Text('Teks Arab', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            detailData['arab'] ?? '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              height: 2,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Latin
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.abc, size: 18, color: Colors.blue),
                              ),
                              const SizedBox(width: 10),
                              const Text('Bacaan Latin', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            detailData['latin'] ?? '',
                            style: const TextStyle(fontSize: 16, height: 1.8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Terjemah
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.translate, size: 18, color: Colors.green),
                              ),
                              const SizedBox(width: 10),
                              const Text('Terjemahan', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            detailData['terjemah'] ?? '',
                            style: const TextStyle(fontSize: 16, height: 1.8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Keutamaan
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.purple.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(Icons.star, size: 18, color: Colors.purple),
                              ),
                              const SizedBox(width: 10),
                              const Text('Keutamaan', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            detailData['keutamaan'] ?? '',
                            style: const TextStyle(fontSize: 16, height: 1.8),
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
}
