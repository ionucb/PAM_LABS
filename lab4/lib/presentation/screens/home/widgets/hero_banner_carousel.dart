import 'package:flutter/material.dart';

import '../../../../domain/entities/banners.dart';
import '../../../widgets/dots_indicator.dart';
import '../../../widgets/promo_banner_card.dart';

/// Caruselul "Autumn Collection 2021". Numarul de slide-uri si slide-ul
/// activ initial vin din JSON (`slides`, `activeSlide`).
class HeroBannerCarousel extends StatefulWidget {
  const HeroBannerCarousel({super.key, required this.banner, this.onTap});

  final HeroBanner banner;
  final VoidCallback? onTap;

  @override
  State<HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<HeroBannerCarousel> {
  late final PageController _controller;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.banner.activeSlide;
    _controller = PageController(initialPage: _page, viewportFraction: 0.9);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = widget.banner;
    return Column(
      children: [
        SizedBox(
          height: 190,
          child: PageView.builder(
            controller: _controller,
            itemCount: banner.slides,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: PromoBannerCard(
                imageUrl: banner.imageUrl,
                title: banner.title,
                label: banner.actionLabel,
                height: 190,
                alignRight: true,
                onTap: widget.onTap,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        DotsIndicator(count: banner.slides, index: _page),
      ],
    );
  }
}
