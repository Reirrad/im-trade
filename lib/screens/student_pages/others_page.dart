import 'package:material_ui/material_ui.dart';
import 'package:im_trade/widgets/marketplace_listing_page.dart';

class OthersPage extends StatelessWidget {
  const OthersPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const MarketplaceListingPage(title: 'Others', marketplaceType: 'OTHERS');
}
