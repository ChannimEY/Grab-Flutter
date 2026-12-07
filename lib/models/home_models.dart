import 'package:flutter/material.dart';

enum PromoArtwork { beans, greenCoffee }

enum MerchantArtwork {
  tubeCoffee,
  sandwich,
  fashion,
  bakery,
  airportRide,
  noodle,
  toast,
  pharmacy,
}

enum MerchantImageFit { cover, contain }

class ServiceCategory {
  const ServiceCategory({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;
}

abstract class HomeItem {
  const HomeItem({required this.title});

  final String title;
}

class PromoOffer extends HomeItem {
  const PromoOffer({
    required super.title,
    required this.subtitle,
    required this.artwork,
  });

  final String subtitle;
  final PromoArtwork artwork;
}

class MerchantOffer extends HomeItem {
  const MerchantOffer({
    required super.title,
    required this.artwork,
    this.imageAssetPath,
    this.imageFit = MerchantImageFit.cover,
    this.promotion,
    this.rating,
    this.distance,
    this.advertised = false,
    this.isSponsored = false,
  });

  final MerchantArtwork artwork;
  final String? imageAssetPath;
  final MerchantImageFit imageFit;
  final String? promotion;
  final double? rating;
  final String? distance;
  final bool advertised;
  final bool isSponsored;

  String get ratingLabel => rating?.toStringAsFixed(1) ?? '';
}

class HomeFeed {
  const HomeFeed({required this.promos, required this.merchants});

  final List<PromoOffer> promos;
  final List<MerchantOffer> merchants;
}
