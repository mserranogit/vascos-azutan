import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/credits_model.dart';

class CreditsRepository {
  const CreditsRepository();

  Future<CreditsData> loadCredits() async {
    final raw = await rootBundle.loadString('assets/data/credits.json');
    return CreditsData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

final creditsRepositoryProvider = Provider<CreditsRepository>((ref) {
  return const CreditsRepository();
});

final creditsProvider = FutureProvider<CreditsData>((ref) async {
  return ref.watch(creditsRepositoryProvider).loadCredits();
});
