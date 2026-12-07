import '../models/home_models.dart';

abstract interface class HomeRepository {
  Future<HomeFeed> loadHomeFeed();
}

// Demo data for the home screen.
class DemoHomeRepository implements HomeRepository {
  @override
  Future<HomeFeed> loadHomeFeed() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    return const HomeFeed(
      promos: [
        PromoOffer(
          title: 'Enjoy 50% off selected menu at Beans & Co',
          subtitle: '50% OFF',
          artwork: PromoArtwork.beans,
        ),
        PromoOffer(
          title: '2 for only 15,000 KHR 45 Coffee favorites',
          subtitle: '2 for 15,000៛',
          artwork: PromoArtwork.greenCoffee,
        ),
      ],
      merchants: [
        MerchantOffer(
          title: 'TUBE Coffee + Koh Pich Island',
          artwork: MerchantArtwork.tubeCoffee,
          imageAssetPath: 'assets/images/tube_coffee.png',
          imageFit: MerchantImageFit.contain,
          promotion: '8,000៛ off',
          rating: 4.8,
          distance: '0.9km',
        ),
        MerchantOffer(
          title: 'Popular.est1996 (Chbar Ampov)',
          artwork: MerchantArtwork.sandwich,
          imageAssetPath: 'assets/images/sandwich.webp',
          promotion: 'Earn 500 GrabCoins',
          rating: 4.6,
          distance: '0.1km',
          advertised: true,
        ),
        MerchantOffer(
          title: '85c Bakery Café Cambodia',
          artwork: MerchantArtwork.bakery,
          imageAssetPath: 'assets/images/bakery.png',
          imageFit: MerchantImageFit.contain,
          promotion: '8,000៛ off',
          rating: 4.7,
          distance: '1.9km',
        ),
        MerchantOffer(
          title: 'Advance Booking (BETA)',
          artwork: MerchantArtwork.airportRide,
          imageAssetPath: 'assets/images/airport_ride.png',
          isSponsored: true,
        ),
        MerchantOffer(
          title: 'បាយប្រហិត និងមីកូរ៉េ',
          artwork: MerchantArtwork.noodle,
          imageAssetPath: 'assets/images/noodle.jpeg',
          promotion: '2,000៛ off',
          rating: 4.1,
          distance: '0.4km',
        ),
        MerchantOffer(
          title: 'សាំងវិចអាំងថ្មីៗ',
          artwork: MerchantArtwork.toast,
          imageAssetPath: 'assets/images/toast.jpg',
          promotion: 'Discounted items',
          rating: 4.6,
          distance: '0.4km',
        ),
      ],
    );
  }
}
