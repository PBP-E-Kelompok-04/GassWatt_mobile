import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/gradient_background.dart';

class FaqItem {
  const FaqItem({
    required this.question,
    required this.answer,
    required this.order,
  });

  final String question;
  final String answer;
  final int order;

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      question: json['question'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      order: json['order'] as int? ?? 0,
    );
  }
}

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  static const _baseUrl = 'http://127.0.0.1:8000/api/v1';

  late Future<List<FaqItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchFaqs();
  }

  Future<List<FaqItem>> _fetchFaqs() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/faq/'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Server mengembalikan status ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));

    // Mendukung response berupa list langsung ATAU dibungkus
    // {"results": [...]} / {"data": [...]}.
    List<dynamic> rawList = [];
    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final inner = decoded['results'] ?? decoded['data'] ?? decoded['faqs'];
      if (inner is List) rawList = inner;
    }

    final items = rawList
        .map((e) => FaqItem.fromJson(e as Map<String, dynamic>))
        .toList();
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  void _reload() {
    setState(() {
      _future = _fetchFaqs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('FAQ'),
        backgroundColor: Colors.transparent,
      ),
      drawer: const LeftDrawer(),
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Frequently Asked Question',
              style: TextStyle(
                color: Color(0xFF1A8A5A),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<FaqItem>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off_outlined, size: 48),
                          const SizedBox(height: 12),
                          const Text('Gagal memuat FAQ.'),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _reload,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  final faqs = snapshot.data ?? [];
                  if (faqs.isEmpty) {
                    return const Center(child: Text('Belum ada FAQ.'));
                  }

                  return ListView.separated(
                    itemCount: faqs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _FaqCard(item: faqs[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
        ),
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.item});

  final FaqItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(
          item.question,
          style: const TextStyle(
            color: Color(0xFF111111),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          Text(
            item.answer,
            style: const TextStyle(
              color: Color(0xFF4A5A51),
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}