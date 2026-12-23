import 'package:material_ui/material_ui.dart';
import '../data/sample_tools.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/category_card.dart';
import '../widgets/net_image.dart';
import '../widgets/search_bar.dart';
import '../widgets/tool_card.dart';
import 'role_select_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  int _navIndex = 0;

  void _goLogin() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const RoleSelectScreen()));

  void _goRegister() => Navigator.push(
      context, MaterialPageRoute(
          builder: (_) => const RoleSelectScreen(isRegister: true)));

  void _onNavTap(int i) {
    if (i == 3) {
      _goLogin(); // Profile tab -> Login
      return;
    }
    setState(() => _navIndex = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      bottomNavigationBar:
          GearBottomNav(currentIndex: _navIndex, onTap: _onNavTap),
      body: SafeArea(
        child: _navIndex == 0
            ? _home()
            : const Center(
                child: Text('Coming soon',
                    style: TextStyle(color: AppTheme.textGrey))),
      ),
    );
  }

  Widget _home() {
    // On wide screens (Chrome) keep an app-like column in the middle.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _topBar(),
              _hero(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: const GearSearchBar(),
              ),
              _title('Popular Categories', action: 'See all'),
              SizedBox(
                height: 104,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: sampleCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, i) => CategoryCard(
                    name: sampleCategories[i].name,
                    imageUrl: sampleCategories[i].imageUrl,
                    icon: sampleCategories[i].icon,
                  ),
                ),
              ),
              _stats(),
              _title('Featured Tools', action: 'View all'),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: sampleTools.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  mainAxisExtent: 250,
                ),
                itemBuilder: (_, i) => ToolCard(tool: sampleTools[i]),
              ),
              _title('How it works'),
              _steps(),
              _shareBanner(),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.build_rounded, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GearShare',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryDark)),
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 13, color: AppTheme.textGrey),
                    SizedBox(width: 2),
                    Text('Pollachi, Tamil Nadu',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.textGrey)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Icon(Icons.notifications_none_rounded,
                color: AppTheme.textDark),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _goLogin,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Text('Login',
                  style: TextStyle(
                      color: AppTheme.primary, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      height: 300,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetImage(url: heroImage, fallbackIcon: Icons.construction),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withAlpha(220),
                  Colors.black.withAlpha(110),
                  Colors.black.withAlpha(30),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('TOOLS MADE EASY',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 12),
                const Text('Rent Tools.\nSave Money.',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        height: 1.15,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('Find the right tools near you, from your neighbours.',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _goRegister,
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46)),
                        child: const Text('Get Started'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _goLogin,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Login',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String text, {String? action}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text,
              style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark)),
          if (action != null)
            Text(action,
                style: const TextStyle(
                    color: AppTheme.primary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _stats() {
    Widget item(String value, String label) => Expanded(
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textGrey)),
            ],
          ),
        );
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          item('500+', 'Tools listed'),
          Container(width: 1, height: 30, color: const Color(0xFFE5E7EB)),
          item('4.8 ★', 'Average rating'),
          Container(width: 1, height: 30, color: const Color(0xFFE5E7EB)),
          item('100%', 'Verified owners'),
        ],
      ),
    );
  }

  Widget _steps() {
    Widget step(IconData icon, String title, String sub) => Expanded(
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: AppTheme.primary, size: 26),
              ),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 2),
              Text(sub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textGrey)),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          step(Icons.search_rounded, 'Find', 'Search nearby tools'),
          step(Icons.event_available_outlined, 'Book', 'Pick your dates'),
          step(Icons.local_shipping_outlined, 'Use', 'Pick up and return'),
        ],
      ),
    );
  }

  Widget _shareBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppTheme.primary, AppTheme.primaryDark]),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Own tools sitting idle?',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('List them on GearShare and earn every week.',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _goRegister,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryDark,
              minimumSize: const Size(90, 42),
            ),
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }
}
