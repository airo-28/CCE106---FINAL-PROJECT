import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config.dart';

class PSGCItem {
  final String code;
  final String name;

  const PSGCItem({required this.code, required this.name});

  factory PSGCItem.fromJson(Map<String, dynamic> json) {
    return PSGCItem(
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'code': code, 'name': name};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PSGCItem &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;
}

class PSGCService {
  static const String baseUrl = 'https://psgc.gitlab.io/api';
  static const String snapshotPath = 'assets/psgc/cotabato_snapshot.json';

  // In-memory cache
  static final Map<String, List<PSGCItem>> _memoryCache = {};

  /// Clears the in-memory PSGC cache (useful in tests).
  static void clearCache() => _memoryCache.clear();

  static Future<List<PSGCItem>?> _readCachedPrefs(String cacheKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(cacheKey);
      if (cachedJson == null) return null;
      final List<dynamic> list = jsonDecode(cachedJson);
      final items = list.map((e) => PSGCItem.fromJson(e)).toList();
      if (items.isEmpty) return null;
      _memoryCache[cacheKey] = items;
      return items;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _writeCachedPrefs(
    String cacheKey,
    List<PSGCItem> items,
  ) async {
    if (items.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        cacheKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  /// Fetch provinces (or Cotabato fallback).
  static Future<List<PSGCItem>> getProvinces() async {
    const cacheKey = 'psgc_provinces';
    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!;
    }

    final cached = await _readCachedPrefs(cacheKey);
    if (cached != null) return cached;

    try {
      final response = await http
          .get(Uri.parse('$baseUrl/provinces.json'))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final List<dynamic> list = jsonDecode(response.body);
        final items = list.map((e) => PSGCItem.fromJson(e)).toList();
        items.sort((a, b) {
          if (a.name.contains('Cotabato')) return -1;
          if (b.name.contains('Cotabato')) return 1;
          return a.name.compareTo(b.name);
        });
        if (items.isNotEmpty) {
          _memoryCache[cacheKey] = items;
          await _writeCachedPrefs(cacheKey, items);
          return items;
        }
      }
    } catch (_) {
      // Fallback to local snapshot
    }

    final fallback = await _loadFallbackSnapshot();
    final items = [fallback['province'] as PSGCItem];
    _memoryCache[cacheKey] = items;
    return items;
  }

  /// Fetch cities/municipalities for a province code
  static Future<List<PSGCItem>> getCitiesMunicipalities(
    String provinceCode,
  ) async {
    final cacheKey = 'psgc_cities_$provinceCode';
    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!;
    }

    final cached = await _readCachedPrefs(cacheKey);
    if (cached != null) return cached;

    try {
      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/provinces/$provinceCode/cities-municipalities.json',
            ),
          )
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final List<dynamic> list = jsonDecode(response.body);
        final items = list.map((e) => PSGCItem.fromJson(e)).toList();
        items.sort((a, b) => a.name.compareTo(b.name));
        if (items.isNotEmpty) {
          _memoryCache[cacheKey] = items;
          await _writeCachedPrefs(cacheKey, items);
          return items;
        }
      }
    } catch (_) {
      // Fallback to local snapshot
    }

    final fallback = await _loadFallbackSnapshot();
    final items = (fallback['municipalities'] as List<PSGCItem>);
    _memoryCache[cacheKey] = items;
    return items;
  }

  /// Fetch barangays for a municipality code
  static Future<List<PSGCItem>> getBarangays(String munCode) async {
    final cacheKey = 'psgc_barangays_$munCode';
    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey]!;
    }

    final cached = await _readCachedPrefs(cacheKey);
    if (cached != null) return cached;

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/cities-municipalities/$munCode/barangays.json'),
          )
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final List<dynamic> list = jsonDecode(response.body);
        final items = list.map((e) => PSGCItem.fromJson(e)).toList();
        items.sort((a, b) => a.name.compareTo(b.name));
        if (items.isNotEmpty) {
          _memoryCache[cacheKey] = items;
          await _writeCachedPrefs(cacheKey, items);
          return items;
        }
      }
    } catch (_) {
      // Fallback
    }

    final fallback = await _loadFallbackSnapshot();
    final map = fallback['barangays'] as Map<String, List<PSGCItem>>;
    final items =
        map[munCode] ??
        (map.values.isNotEmpty ? map.values.first : <PSGCItem>[]);
    _memoryCache[cacheKey] = items;
    return items;
  }

  /// Resolves the fixed service-area province from a PSGC province list.
  ///
  /// The bundled snapshot names it "Cotabato (North Cotabato)" while the PSGC
  /// API names it "Cotabato"; both use code 124700000. Match the code first,
  /// then either name variant. South Cotabato must never match.
  static PSGCItem? findServiceProvince(List<PSGCItem> items) {
    for (final item in items) {
      if (item.code == AppConfig.serviceProvinceCode) return item;
    }
    for (final item in items) {
      final name = item.name.trim().toLowerCase();
      if (name.contains('south cotabato')) continue;
      if (name == 'cotabato' ||
          name == 'north cotabato' ||
          name.startsWith('cotabato (north cotabato')) {
        return item;
      }
    }
    return null;
  }

  /// Resolves Tulunan from a PSGC municipality list (code first, then name).
  static PSGCItem? findServiceMunicipality(List<PSGCItem> items) {
    for (final item in items) {
      if (item.code == AppConfig.serviceMunicipalityCode) return item;
    }
    for (final item in items) {
      if (item.name.trim().toLowerCase() == 'tulunan') return item;
    }
    return null;
  }

  /// True when a saved address belongs to the supported service area.
  static bool isServiceAreaAddress(String province, String municipality) {
    final provinceName = province.trim().toLowerCase();
    final isCotabato =
        provinceName.contains('cotabato') &&
        !provinceName.contains('south cotabato');
    return isCotabato && municipality.trim().toLowerCase() == 'tulunan';
  }

  /// Barangays of the fixed service municipality, using the same offline
  /// cache and bundled-snapshot fallback as the other PSGC lookups.
  static Future<List<PSGCItem>> getServiceAreaBarangays() =>
      getBarangays(AppConfig.serviceMunicipalityCode);

  static Future<Map<String, dynamic>> _loadFallbackSnapshot() async {
    final raw = await rootBundle.loadString(snapshotPath);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final provMap = data['province'] as Map<String, dynamic>;
    final munList = (data['municipalities'] as List<dynamic>)
        .map((e) => PSGCItem.fromJson(e as Map<String, dynamic>))
        .toList();
    final brgyMapRaw = data['barangays'] as Map<String, dynamic>;
    final brgyMap = <String, List<PSGCItem>>{};
    for (final entry in brgyMapRaw.entries) {
      brgyMap[entry.key] = (entry.value as List<dynamic>)
          .map((e) => PSGCItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return {
      'province': PSGCItem.fromJson(provMap),
      'municipalities': munList,
      'barangays': brgyMap,
    };
  }
}
