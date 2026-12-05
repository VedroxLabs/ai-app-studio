import 'dart:convert';

import 'package:flutter/services.dart';

class ContentItem {
  const ContentItem({
    required this.id,
    required this.title,
    required this.body,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) => ContentItem(
    id: json['id'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
  );

  final int id;
  final String title;
  final String body;

  static Future<List<ContentItem>> loadAll(AssetBundle bundle) async {
    final raw = await bundle.loadString('assets/content/items.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ContentItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
