import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CachedTileProvider extends TileProvider {
  CachedTileProvider({required this.userAgent});
  final String userAgent;

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return CachedNetworkImageProvider(
      getTileUrl(coordinates, options),
      headers: {
        'User-Agent': '$userAgent (package:fixit_app)',
        'Accept': 'image/webp,image/apng,image/svg+xml,image*;q=0.8',
        'Referer': 'https://app.fixit.com', 
      },
    );
  }
}

class MapConfig {
  static String getUrl(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
    }
    return 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';
  }

  static const String userAgent = 'FixIt-App-Mobile-Client/1.1';
  static const List<String> subdomains = ['a', 'b', 'c']; 
}

