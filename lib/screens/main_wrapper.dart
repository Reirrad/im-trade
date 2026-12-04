import 'package:material_ui/material_ui.dart';
import 'package:im_trade/screens/admin/admin_main_page.dart';
import 'package:im_trade/screens/login_page.dart';
import 'package:im_trade/screens/student_pages/main_page.dart';
import 'package:im_trade/services/auth_service.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  String? userRole;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final role = await AuthService.getCurrentUserRole();
    if (!mounted) return;

    if (role != 'admin' && role != 'student') {
      await AuthService.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
      return;
    }

    setState(() {
      userRole = role;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (userRole == 'admin') {
      return const AdminMainPage();
    }
    return const MainPage();
  }
}
