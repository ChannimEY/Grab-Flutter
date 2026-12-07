import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../data/home_repository.dart';
import '../models/home_models.dart';

const _grabGreen = Color(0xFF00A86B);
const _ink = Color(0xFF17191A);
const _softMint = Color(0xFFEAF9F8);

class GrabHomePage extends StatefulWidget {
  const GrabHomePage({super.key, required this.repository});

  final HomeRepository repository;

  @override
  State<GrabHomePage> createState() => _GrabHomePageState();
}

class _GrabHomePageState extends State<GrabHomePage> {
  late Future<HomeFeed> _homeFeed;
  bool _showBottomBar = true;
  bool _isAtTop = true;
  int _selectedTab = 0;

  static const _categories = <ServiceCategory>[
    ServiceCategory(
      title: 'Transport',
      icon: Icons.electric_rickshaw,
      color: Color(0xFF098A4F),
    ),
    ServiceCategory(
      title: 'Food',
      icon: Icons.rice_bowl,
      color: Color(0xFFF3A900),
    ),
    ServiceCategory(
      title: 'Express',
      icon: Icons.inventory_2_rounded,
      color: Color(0xFFE88428),
    ),
    ServiceCategory(
      title: 'GoNow',
      icon: Icons.location_on,
      color: Color(0xFFE74C3C),
    ),
    ServiceCategory(
      title: 'Mart',
      icon: Icons.shopping_basket,
      color: Color(0xFF04A968),
    ),
    ServiceCategory(
      title: 'Mall',
      icon: Icons.shopping_bag,
      color: Color(0xFF777777),
    ),
    ServiceCategory(
      title: 'Nham24',
      icon: Icons.health_and_safety,
      color: Color(0xFF23BDB2),
    ),
    ServiceCategory(
      title: 'All',
      icon: Icons.grid_view_rounded,
      color: Color(0xFF119A55),
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Reuse this Future on rebuilds.
    _homeFeed = widget.repository.loadHomeFeed();
  }

  bool _onScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    final atTop =
        notification.metrics.pixels <= notification.metrics.minScrollExtent + 1;
    final direction = notification.direction;
    final showBar = switch (direction) {
      ScrollDirection.reverse => false,
      ScrollDirection.forward => true,
      ScrollDirection.idle => _showBottomBar,
    };

    if (atTop != _isAtTop || showBar != _showBottomBar) {
      setState(() {
        _isAtTop = atTop;
        _showBottomBar = atTop ? true : showBar;
      });
    }
    return false;
  }

  void _retryLoading() {
    setState(() => _homeFeed = widget.repository.loadHomeFeed());
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: _isAtTop ? const Color(0xFF4FC2B7) : Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: NotificationListener<UserScrollNotification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _HomeHeader(topInset: topInset)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 14, 15, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CategoryGrid(categories: _categories),
                      const SizedBox(height: 14),
                      const _WalletRow(),
                      const SizedBox(height: 23),
                      FutureBuilder<HomeFeed>(
                        future: _homeFeed,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const _FeedLoading();
                          }
                          if (snapshot.hasError) {
                            return _FeedError(onRetry: _retryLoading);
                          }
                          final feed = snapshot.data;
                          if (feed == null) {
                            return _FeedError(onRetry: _retryLoading);
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _PromoSection(promos: feed.promos),
                              const SizedBox(height: 34),
                              _MerchantGrid(merchants: feed.merchants),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: ClipRect(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            height: _showBottomBar ? 65 + bottomInset : 0,
            child: _showBottomBar
                ? _BottomNavigation(
                    selectedIndex: _selectedTab,
                    bottomInset: bottomInset,
                    onSelected: (index) => setState(() => _selectedTab = index),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF62C9A6), Color(0xFF4ABBC8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(15, topInset + 8, 15, 10),
        child: Row(
          children: [
            _RoundHeaderButton(
              icon: Icons.qr_code_scanner_rounded,
              backgroundColor: Colors.white.withValues(alpha: 0.20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const TextField(
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search the Grab app',
                    hintStyle: TextStyle(color: Color(0xFF9B9B9B)),
                    prefixIcon: Icon(Icons.search, color: Color(0xFF383D3C)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _RoundHeaderButton(
              icon: Icons.person,
              backgroundColor: const Color(0xFFDFF4F1),
              iconColor: const Color(0xFF279B8E),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundHeaderButton extends StatelessWidget {
  const _RoundHeaderButton({
    required this.icon,
    required this.backgroundColor,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Icon(icon, color: iconColor, size: 25),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<ServiceCategory> categories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: categories.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
        childAspectRatio: 1.04,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return Container(
          decoration: BoxDecoration(
            color: _softMint,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(category.icon, size: 31, color: category.color),
              const SizedBox(height: 5),
              Text(
                category.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WalletRow extends StatelessWidget {
  const _WalletRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: _WalletTile(
            caption: 'Payment',
            title: 'Add a card',
            icon: Icons.credit_card,
            iconColor: _grabGreen,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _WalletTile(
            caption: 'GrabRewards',
            title: '0',
            icon: Icons.monetization_on,
            iconColor: const Color(0xFFE8A800),
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _WalletTile extends StatelessWidget {
  const _WalletTile({
    required this.caption,
    required this.title,
    required this.icon,
    required this.iconColor,
    this.onTap,
  });

  final String caption;
  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 55,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFDADADA)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    caption,
                    style: const TextStyle(
                      color: Color(0xFF777777),
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(icon, color: iconColor, size: 24),
          ],
        ),
      ),
    );
  }
}

class _PromoSection extends StatelessWidget {
  const _PromoSection({required this.promos});

  final List<PromoOffer> promos;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = width * 0.84;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text(
              'Order Now',
              style: TextStyle(
                color: _ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 19,
              height: 19,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF9DA2A2),
              ),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: cardWidth / 2 + 39,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: promos.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) => SizedBox(
              width: cardWidth,
              child: _PromoCard(promo: promos[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo});

  final PromoOffer promo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 2,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: promo.artwork == PromoArtwork.beans
                ? const _BeansPromoArtwork()
                : const _CoffeePromoArtwork(),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          promo.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: _ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _BeansPromoArtwork extends StatelessWidget {
  const _BeansPromoArtwork();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFDFFCF0), Color(0xFFB7EAD4), Color(0xFFF9FFE8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -13,
            bottom: -19,
            child: Container(
              width: 195,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFF50BC7D),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 12,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Text(
                'BEANS\n& CO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF374D3F),
                  fontSize: 7,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 14,
            child: Text(
              '50%',
              style: TextStyle(
                fontSize: 44,
                height: 1,
                fontWeight: FontWeight.w900,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 2.5
                  ..color = const Color(0xFF35A71F),
              ),
            ),
          ),
          const Positioned(
            left: 13,
            bottom: 18,
            child: Text(
              '50%',
              style: TextStyle(
                color: Color(0xFFF1EC35),
                fontSize: 44,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const Positioned(
            left: 14,
            bottom: 5,
            child: Text(
              'GrabFood',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Positioned(
            right: 12,
            top: 19,
            child: Text('🧋  🧋  🧋', style: TextStyle(fontSize: 30)),
          ),
          const Positioned(
            right: 22,
            bottom: 9,
            child: Text(
              'BEANS & CO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoffeePromoArtwork extends StatelessWidget {
  const _CoffeePromoArtwork();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF063E27), Color(0xFF008C43), Color(0xFF006C36)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -23,
            right: -10,
            left: 80,
            child: Container(
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFFFB318),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 12,
            top: 25,
            child: Text(
              '2 for only\n15,000៛',
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                height: 1.05,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const Positioned(
            right: 13,
            top: 31,
            child: Text('🥤  🥤', style: TextStyle(fontSize: 38)),
          ),
          const Positioned(
            left: 12,
            bottom: 8,
            child: Text(
              'GrabFood',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Positioned(
            right: 12,
            bottom: 8,
            child: Text(
              '45 COFFEE',
              style: TextStyle(
                color: Color(0xFFFFD35B),
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MerchantGrid extends StatelessWidget {
  const _MerchantGrid({required this.merchants});

  final List<MerchantOffer> merchants;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: merchants.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.84,
      ),
      itemBuilder: (context, index) =>
          _MerchantCard(merchant: merchants[index]),
    );
  }
}

class _MerchantCard extends StatelessWidget {
  const _MerchantCard({required this.merchant});

  final MerchantOffer merchant;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD8D8D8)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _MerchantCardImage(merchant: merchant),
                if (merchant.advertised)
                  const Positioned(
                    top: 7,
                    left: 7,
                    child: _SmallBadge(text: 'Ad', dark: true),
                  ),
                if (merchant.promotion != null)
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: _SmallBadge(text: merchant.promotion!),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    merchant.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 12,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (merchant.isSponsored)
                    const Row(
                      children: [
                        Icon(Icons.circle, color: _grabGreen, size: 17),
                        SizedBox(width: 5),
                        Text(
                          'Grab',
                          style: TextStyle(color: Colors.grey, fontSize: 10),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        if (merchant.rating != null) ...[
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFB700),
                            size: 17,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            merchant.ratingLabel,
                            style: const TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 10,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (merchant.distance != null) ...[
                          const Icon(
                            Icons.restaurant,
                            color: Color(0xFF707474),
                            size: 15,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            merchant.distance!,
                            style: const TextStyle(
                              color: Color(0xFF777777),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({required this.text, this.dark = false});

  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: dark ? const Color(0xCC424242) : const Color(0xFFF58A12),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(2),
        ),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MerchantCardImage extends StatelessWidget {
  const _MerchantCardImage({required this.merchant});

  final MerchantOffer merchant;

  @override
  Widget build(BuildContext context) {
    final imagePath = merchant.imageAssetPath;
    if (imagePath == null) {
      return _MerchantArtworkView(artwork: merchant.artwork);
    }

    return Image.asset(
      imagePath,
      fit: merchant.imageFit == MerchantImageFit.contain
          ? BoxFit.contain
          : BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          _MerchantArtworkView(artwork: merchant.artwork),
    );
  }
}

class _MerchantArtworkView extends StatelessWidget {
  const _MerchantArtworkView({required this.artwork});

  final MerchantArtwork artwork;

  @override
  Widget build(BuildContext context) {
    switch (artwork) {
      case MerchantArtwork.tubeCoffee:
        return Container(
          color: Colors.white,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.coffee, color: const Color(0xFFFFD400), size: 62),
              const Text(
                'TUBE COFFEE',
                style: TextStyle(
                  color: _ink,
                  fontSize: 15,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      case MerchantArtwork.sandwich:
        return Container(
          color: const Color(0xFFFFFDF8),
          alignment: Alignment.center,
          child: const Text('🥪', style: TextStyle(fontSize: 78)),
        );
      case MerchantArtwork.fashion:
        return Container(
          color: Colors.black,
          alignment: Alignment.center,
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'ENA’S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontFamily: 'serif',
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'B R A N D',
                style: TextStyle(color: Colors.white, fontSize: 8),
              ),
            ],
          ),
        );
      case MerchantArtwork.bakery:
        return Container(
          color: const Color(0xFFFAF7F5),
          alignment: Alignment.center,
          child: Container(
            width: 154,
            height: 154,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFB71331),
              shape: BoxShape.circle,
            ),
            child: const Text(
              '85°C\nDaily Cafe',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                height: 0.95,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        );
      case MerchantArtwork.airportRide:
        return Container(
          color: const Color(0xFFD9F9E0),
          alignment: Alignment.center,
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Tap', style: TextStyle(color: _grabGreen, fontSize: 23)),
              SizedBox(height: 5),
              Icon(Icons.calendar_month, color: Color(0xFF006B4C), size: 48),
              SizedBox(height: 8),
              Text(
                'to pre-book\nairport ride',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _grabGreen,
                  fontSize: 19,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      case MerchantArtwork.noodle:
        return Container(
          color: const Color(0xFFEAD6B5),
          alignment: Alignment.center,
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🍜', style: TextStyle(fontSize: 75)),
              Text(
                'NOODLE HOUSE',
                style: TextStyle(
                  color: Color(0xFF59371D),
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      case MerchantArtwork.toast:
        return Container(
          color: const Color(0xFFFFF0E1),
          alignment: Alignment.center,
          child: const Text('🥪', style: TextStyle(fontSize: 82)),
        );
      case MerchantArtwork.pharmacy:
        return Container(
          color: Colors.white,
          alignment: Alignment.center,
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_box, color: Color(0xFF1A9B48), size: 95),
              Text(
                'Niroth Pharmacy',
                style: TextStyle(
                  color: Color(0xFF174575),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _FeedLoading extends StatelessWidget {
  const _FeedLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 214,
      child: Center(
        child: CircularProgressIndicator(color: _grabGreen, strokeWidth: 2.5),
      ),
    );
  }
}

class _FeedError extends StatelessWidget {
  const _FeedError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Could not load offers. Please try again.'),
          const SizedBox(height: 10),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({
    required this.selectedIndex,
    required this.bottomInset,
    required this.onSelected,
  });

  final int selectedIndex;
  final double bottomInset;
  final ValueChanged<int> onSelected;

  static const _items = <(IconData, IconData, String)>[
    (Icons.home_rounded, Icons.home_outlined, 'Home'),
    (
      Icons.account_balance_wallet_rounded,
      Icons.account_balance_wallet_outlined,
      'Payment',
    ),
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Activity'),
    (Icons.chat_bubble_rounded, Icons.chat_bubble_outline_rounded, 'Messages'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65 + bottomInset,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDEDED))),
      ),
      child: Row(
        children: [
          for (var index = 0; index < _items.length; index++)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(index),
                child: _NavigationItem(
                  active: index == selectedIndex,
                  icon: index == selectedIndex
                      ? _items[index].$1
                      : _items[index].$2,
                  label: _items[index].$3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.active,
    required this.icon,
    required this.label,
  });

  final bool active;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = active ? _grabGreen : const Color(0xFF747777);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 21),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
