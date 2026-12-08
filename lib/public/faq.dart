import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/widgets/header.dart';
import 'package:gasswatt_mobile/widgets/footer.dart';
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
  late Future<List<FaqItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchFaqs();
  }

  Future<List<FaqItem>> _fetchFaqs() async {
    final response = await http
        .get(Uri.parse('$apiBaseUrl/faq/'))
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
      appBar: appBar('FAQ'),
      drawer: const LeftDrawer(),
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeader(),
                const Text(
                  'FAQ',
                  style: TextStyle(
                    color: Color(0xFF0E3D2A),
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Frequently Asked Questions',
                  style: TextStyle(
                    color: Color(0xFF1A8A5A),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: FutureBuilder<List<FaqItem>>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF1A8A5A),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_off_outlined,
                                size: 48,
                                color: Color(0xFF5F7A6C),
                              ),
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
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: faqs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            _FaqCard(item: faqs[index]),
                      );
                    },
                  ),
                ),
                const SiteFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FaqCard extends StatefulWidget {
  const _FaqCard({required this.item});

  final FaqItem item;

  @override
  State<_FaqCard> createState() => _FaqCardState();
}

class _FaqCardState extends State<_FaqCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E3D2A).withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        onExpansionChanged: (value) => setState(() => _open = value),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        trailing: AnimatedRotation(
          turns: _open ? 0.5 : 0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF9AAFA4), width: 1.5),
            ),
            child: const Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: Color(0xFF5F7A6C),
            ),
          ),
        ),
        title: Text(
          widget.item.question,
          style: const TextStyle(
            color: Color(0xFF111111),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          Text(
            widget.item.answer,
            style: const TextStyle(
              color: Color(0xFF4A5A51),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}