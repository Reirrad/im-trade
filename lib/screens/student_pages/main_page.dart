import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/screens/student_pages/add_product_page.dart';
import 'package:im_trade/screens/student_pages/csr_page.dart';
import 'package:im_trade/screens/student_pages/etr_page.dart';
import 'package:im_trade/screens/student_pages/others_page.dart';
import 'package:im_trade/screens/student_pages/profile_page.dart';
import 'package:im_trade/theme/app_icon.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex = 1;
  int _listingRefreshVersion = 0;

  String get _currentMarketplaceType {
    switch (currentIndex) {
      case 0:
        return 'CSR';
      case 1:
        return 'ETR';
      case 2:
      default:
        return 'OTHERS';
    }
  }

  Future<void> _openAddProduct() async {
    final marketplaceType = _currentMarketplaceType;
    final published = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddProductPage(marketplaceType: marketplaceType),
      ),
    );

    if (!mounted || published != true) return;
    setState(() => _listingRefreshVersion++);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Listing published in $marketplaceType.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      CSRPage(key: ValueKey('csr-$_listingRefreshVersion')),
      ETRPage(key: ValueKey('etr-$_listingRefreshVersion')),
      OthersPage(key: ValueKey('others-$_listingRefreshVersion')),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: pages),
      floatingActionButton: currentIndex == 3
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAddProduct,
              tooltip: 'Create listing',
              icon: const Icon(Icons.add_rounded),
              label: const Text('List item'),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => setState(() => currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'CSR',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'ETR',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Others',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
