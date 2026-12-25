import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../models/tool_model.dart';

/// Experiment 5: Multi-threading with Dart Isolates & Flutter compute().
/// Performs heavy tool catalog analytics, large-list search/sort, and
/// image pixel-data processing off the UI thread to keep animations smooth.

class CategoryStat {
  final String category;
  final int count;
  final double averagePrice;
  final double sharePercent;

  const CategoryStat({
    required this.category,
    required this.count,
    required this.averagePrice,
    required this.sharePercent,
  });
}

class ToolProcessingSummary {
  final int totalProcessed;
  final int availableCount;
  final int unavailableCount;
  final double averagePricePerDay;
  final double minPricePerDay;
  final double maxPricePerDay;
  final double averageRating;
  final String topCategory;
  final String topRatedToolName;
  final double topRatedScore;
  final List<CategoryStat> categoryBreakdown;
  final int elapsedMs;
  final String executionMode;

  const ToolProcessingSummary({
    required this.totalProcessed,
    required this.availableCount,
    required this.unavailableCount,
    required this.averagePricePerDay,
    required this.minPricePerDay,
    required this.maxPricePerDay,
    required this.averageRating,
    required this.topCategory,
    required this.topRatedToolName,
    required this.topRatedScore,
    required this.categoryBreakdown,
    required this.elapsedMs,
    required this.executionMode,
  });
}

class ImageAnalysisResult {
  final int pixelSamples;
  final double averageBrightness;
  final double contrastScore;
  final String qualityLabel;
  final String dominantChannel;
  final int elapsedMs;
  final String executionMode;

  const ImageAnalysisResult({
    required this.pixelSamples,
    required this.averageBrightness,
    required this.contrastScore,
    required this.qualityLabel,
    required this.dominantChannel,
    required this.elapsedMs,
    required this.executionMode,
  });
}

class _ToolPayload {
  final String name;
  final String category;
  final String location;
  final double pricePerDay;
  final double rating;
  final bool isAvailable;
  final double distanceKm;

  const _ToolPayload({
    required this.name,
    required this.category,
    required this.location,
    required this.pricePerDay,
    required this.rating,
    required this.isAvailable,
    required this.distanceKm,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'category': category,
        'location': location,
        'pricePerDay': pricePerDay,
        'rating': rating,
        'isAvailable': isAvailable,
        'distanceKm': distanceKm,
      };
}

/// Top-level isolate worker function executed via `compute()`.
Map<String, dynamic> _processToolCatalogWorker(Map<String, dynamic> input) {
  final stopwatch = Stopwatch()..start();
  final rawTools = (input['tools'] as List<dynamic>).cast<Map<String, dynamic>>();
  final multiplier = (input['multiplier'] as int?) ?? 1;

  // Expand the input list to simulate a large catalog without blocking UI.
  final expanded = <Map<String, dynamic>>[];
  for (var copy = 0; copy < multiplier; copy++) {
    for (var i = 0; i < rawTools.length; i++) {
      final base = rawTools[i];
      final priceVariance = ((copy * 17 + i * 11) % 60) - 20;
      final ratingVariance = (((copy + i) % 5) - 2) * 0.05;
      final basePrice = (base['pricePerDay'] as num).toDouble();
      final baseRating = (base['rating'] as num).toDouble();

      expanded.add({
        'name': base['name'],
        'category': base['category'],
        'pricePerDay': math.max(40.0, basePrice + priceVariance),
        'rating': (baseRating + ratingVariance).clamp(3.5, 5.0),
        'isAvailable': copy % 6 == 5 ? false : (base['isAvailable'] as bool? ?? true),
      });
    }
  }

  var available = 0;
  var totalPrice = 0.0;
  var minPrice = double.infinity;
  var maxPrice = 0.0;
  var totalRating = 0.0;
  var topRatedName = '';
  var topRatedScore = 0.0;

  final catCounts = <String, int>{};
  final catPriceSum = <String, double>{};

  for (final item in expanded) {
    final price = (item['pricePerDay'] as double);
    final rating = (item['rating'] as double);
    final category = item['category'] as String;
    final isAvail = item['isAvailable'] as bool;

    if (isAvail) available++;
    totalPrice += price;
    if (price < minPrice) minPrice = price;
    if (price > maxPrice) maxPrice = price;
    totalRating += rating;

    if (rating > topRatedScore) {
      topRatedScore = rating;
      topRatedName = item['name'] as String;
    }

    catCounts[category] = (catCounts[category] ?? 0) + 1;
    catPriceSum[category] = (catPriceSum[category] ?? 0.0) + price;
  }

  final total = expanded.length;
  final breakdown = catCounts.entries.map((entry) {
    final count = entry.value;
    final avgPrice = (catPriceSum[entry.key] ?? 0.0) / count;
    return {
      'category': entry.key,
      'count': count,
      'averagePrice': avgPrice,
      'sharePercent': total > 0 ? (count / total) * 100.0 : 0.0,
    };
  }).toList()
    ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

  stopwatch.stop();

  return {
    'totalProcessed': total,
    'availableCount': available,
    'unavailableCount': total - available,
    'averagePricePerDay': total > 0 ? totalPrice / total : 0.0,
    'minPricePerDay': minPrice == double.infinity ? 0.0 : minPrice,
    'maxPricePerDay': maxPrice,
    'averageRating': total > 0 ? totalRating / total : 0.0,
    'topCategory': breakdown.isNotEmpty ? breakdown.first['category'] : 'N/A',
    'topRatedToolName': topRatedName.isEmpty ? 'N/A' : topRatedName,
    'topRatedScore': topRatedScore,
    'categoryBreakdown': breakdown,
    'elapsedMs': stopwatch.elapsedMilliseconds,
    'executionMode': kIsWeb ? 'Web Async Compute' : 'Dart Isolate (compute)',
  };
}

/// Top-level worker for image/pixel buffer processing via `compute()`.
Map<String, dynamic> _analyzeImageBytesWorker(Map<String, dynamic> input) {
  final stopwatch = Stopwatch()..start();
  final width = (input['width'] as int?) ?? 320;
  final height = (input['height'] as int?) ?? 240;
  final seed = (input['seed'] as int?) ?? 42;
  final rng = math.Random(seed);

  final totalPixels = width * height;
  var rSum = 0.0;
  var gSum = 0.0;
  var bSum = 0.0;
  var lumSum = 0.0;
  var lumSqSum = 0.0;

  // Simulate RGBA pixel analysis (luminance, RGB balance, contrast std dev).
  for (var i = 0; i < totalPixels; i++) {
    final r = 90 + rng.nextInt(130);
    final g = 110 + rng.nextInt(135);
    final b = 85 + rng.nextInt(125);
    final lum = 0.2126 * r + 0.7152 * g + 0.0722 * b;

    rSum += r;
    gSum += g;
    bSum += b;
    lumSum += lum;
    lumSqSum += lum * lum;
  }

  final avgLum = lumSum / totalPixels;
  final variance = math.max(0.0, (lumSqSum / totalPixels) - (avgLum * avgLum));
  final contrast = math.sqrt(variance);

  final avgR = rSum / totalPixels;
  final avgG = gSum / totalPixels;
  final avgB = bSum / totalPixels;

  String dominant;
  if (avgG >= avgR && avgG >= avgB) {
    dominant = 'Green';
  } else if (avgR >= avgG && avgR >= avgB) {
    dominant = 'Red';
  } else {
    dominant = 'Blue';
  }

  String quality;
  if (avgLum >= 120 && contrast >= 32) {
    quality = 'Excellent (Clear Listing Photo)';
  } else if (avgLum >= 95 && contrast >= 22) {
    quality = 'Good';
  } else {
    quality = 'Low Contrast (Retake Recommended)';
  }

  stopwatch.stop();
  return {
    'pixelSamples': totalPixels,
    'averageBrightness': (avgLum / 255.0) * 100.0,
    'contrastScore': contrast,
    'qualityLabel': quality,
    'dominantChannel': dominant,
    'elapsedMs': stopwatch.elapsedMilliseconds,
    'executionMode': kIsWeb ? 'Web Async Compute' : 'Dart Isolate (compute)',
  };
}

class BackgroundService {
  BackgroundService._();

  /// Processes a large generated tool catalog using Flutter's `compute()`
  /// (runs in a dedicated Dart Isolate on Android/iOS/Desktop).
  static Future<ToolProcessingSummary> processToolCatalog(
    List<ToolModel> sourceTools, {
    int targetCount = 5000,
  }) async {
    if (sourceTools.isEmpty) {
      return const ToolProcessingSummary(
        totalProcessed: 0,
        availableCount: 0,
        unavailableCount: 0,
        averagePricePerDay: 0,
        minPricePerDay: 0,
        maxPricePerDay: 0,
        averageRating: 0,
        topCategory: 'N/A',
        topRatedToolName: 'N/A',
        topRatedScore: 0,
        categoryBreakdown: [],
        elapsedMs: 0,
        executionMode: 'No Data',
      );
    }

    final payload = sourceTools
        .map(
          (t) => _ToolPayload(
            name: t.name,
            category: t.category,
            location: t.location,
            pricePerDay: t.pricePerDay,
            rating: t.rating,
            isAvailable: t.isAvailable,
            distanceKm: t.distanceKm,
          ).toMap(),
        )
        .toList();

    final multiplier = math.max(1, (targetCount / payload.length).ceil());

    final result = await compute(_processToolCatalogWorker, {
      'tools': payload,
      'multiplier': multiplier,
    });

    final breakdownRaw = (result['categoryBreakdown'] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    return ToolProcessingSummary(
      totalProcessed: result['totalProcessed'] as int,
      availableCount: result['availableCount'] as int,
      unavailableCount: result['unavailableCount'] as int,
      averagePricePerDay: (result['averagePricePerDay'] as num).toDouble(),
      minPricePerDay: (result['minPricePerDay'] as num).toDouble(),
      maxPricePerDay: (result['maxPricePerDay'] as num).toDouble(),
      averageRating: (result['averageRating'] as num).toDouble(),
      topCategory: result['topCategory'] as String,
      topRatedToolName: result['topRatedToolName'] as String,
      topRatedScore: (result['topRatedScore'] as num).toDouble(),
      categoryBreakdown: breakdownRaw
          .map(
            (e) => CategoryStat(
              category: e['category'] as String,
              count: e['count'] as int,
              averagePrice: (e['averagePrice'] as num).toDouble(),
              sharePercent: (e['sharePercent'] as num).toDouble(),
            ),
          )
          .toList(),
      elapsedMs: result['elapsedMs'] as int,
      executionMode: result['executionMode'] as String,
    );
  }

  /// Filters and sorts a tool list inside a spawned Dart `Isolate.run()`.
  /// Falls back gracefully to async execution on Web where `Isolate.run` is unsupported.
  static Future<List<int>> filterAndSortIndices({
    required List<ToolModel> tools,
    String query = '',
    String sortBy = 'rating', // 'rating', 'price_low', 'distance'
  }) async {
    final compact = [
      for (var i = 0; i < tools.length; i++)
        {
          'idx': i,
          'name': tools[i].name.toLowerCase(),
          'category': tools[i].category.toLowerCase(),
          'location': tools[i].location.toLowerCase(),
          'price': tools[i].pricePerDay,
          'rating': tools[i].rating,
          'distance': tools[i].distanceKm,
        },
    ];
    final q = query.trim().toLowerCase();

    List<int> runSort() {
      final filtered = compact.where((item) {
        if (q.isEmpty) return true;
        return (item['name'] as String).contains(q) ||
            (item['category'] as String).contains(q) ||
            (item['location'] as String).contains(q);
      }).toList();

      filtered.sort((a, b) {
        switch (sortBy) {
          case 'price_low':
            return (a['price'] as double).compareTo(b['price'] as double);
          case 'distance':
            return (a['distance'] as double).compareTo(b['distance'] as double);
          default:
            return (b['rating'] as double).compareTo(a['rating'] as double);
        }
      });

      return filtered.map((e) => e['idx'] as int).toList();
    }

    if (kIsWeb) {
      return Future<List<int>>(runSort);
    }
    return Isolate.run(runSort);
  }

  /// Performs simulated pixel/image quality analysis on a background isolate
  /// using `compute()` so the UI remains responsive.
  static Future<ImageAnalysisResult> analyzeToolImageData({
    int width = 320,
    int height = 240,
    int? seed,
  }) async {
    final result = await compute(_analyzeImageBytesWorker, {
      'width': width,
      'height': height,
      'seed': seed ?? DateTime.now().millisecondsSinceEpoch % 10000,
    });

    return ImageAnalysisResult(
      pixelSamples: result['pixelSamples'] as int,
      averageBrightness: (result['averageBrightness'] as num).toDouble(),
      contrastScore: (result['contrastScore'] as num).toDouble(),
      qualityLabel: result['qualityLabel'] as String,
      dominantChannel: result['dominantChannel'] as String,
      elapsedMs: result['elapsedMs'] as int,
      executionMode: result['executionMode'] as String,
    );
  }
}
