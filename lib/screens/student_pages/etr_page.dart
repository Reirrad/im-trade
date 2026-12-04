import 'package:material_ui/material_ui.dart';
import 'package:im_trade/widgets/marketplace_listing_page.dart';

class ETRPage extends StatelessWidget {
  const ETRPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const MarketplaceListingPage(title: 'ETR', marketplaceType: 'ETR');
}
