import 'package:material_ui/material_ui.dart';
import '../data/sample_tools.dart';
import '../models/booking_model.dart';
import '../models/notification_model.dart';
import '../models/tool_model.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../services/booking_service.dart';
import '../services/notification_service.dart';
import '../services/tool_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/session_manager.dart';
import '../widgets/category_card.dart';
import '../widgets/dashboard_tool_card.dart';
import '../widgets/search_bar.dart';
import 'my_rentals_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import 'tool_details_screen.dart';
import 'tool_listing_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentTab = 0;
  final TextEditingController _searchCtrl = TextEditingController();

  bool _loading = true;
  List<ToolModel> _tools = [];
  List<BookingModel> _bookings = [];
  List<AppNotification> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    setState(() => _loading = true);

    List<ToolModel> tools = sampleTools;
    List<BookingModel> bookings = [];
    List<AppNotification> notifications = [];

    try {
      tools = await ToolService.fetchTools();
    } catch (_) {
      tools = sampleTools;
    }

    try {
      bookings = await BookingService.fetchUserBookings(userId);
    } catch (_) {}

    try {
      notifications = await NotificationService.fetchNotifications(userId);
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _tools = tools;
      _bookings = bookings;
      _notifications = notifications;
      _loading = false;
    });
  }

  void _openToolListing({String query = '', String category = 'All'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ToolListingScreen(
          initialQuery: query,
          initialCategory: category,
        ),
      ),
    ).then((_) => _loadDashboardData());
  }

  void _openToolDetails(ToolModel tool) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ToolDetailsScreen(tool: tool)),
    ).then((_) => _loadDashboardData());
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    final pages = [
      _buildDashboardHome(unreadCount),
      const ToolListingScreen(embedded: true),
      const MyRentalsScreen(embedded: true),
      const ProfileScreen(embedded: true),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      body: pages[_currentTab],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(18),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          onTap: (index) => setState(() => _currentTab = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textGrey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.build_circle_outlined),
              label: 'Tools',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'My Rentals',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardHome(int unreadCount) {
    final user = SessionManager.instance.currentUser ??
        const UserModel(
          id: 'guest_user',
          name: 'User',
          email: 'user@gearshare.app',
          phone: '9876543210',
        );

    final availableTools =
        _tools.where((t) => t.isAvailable).take(4).toList();
    final activeRentals = _bookings
        .where((b) => b.bookingStatus != 'Cancelled' && b.returnStatus != 'Returned')
        .length;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: RefreshIndicator(
            onRefresh: _loadDashboardData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headerBar(user, unreadCount),
                  _welcomeBanner(user, availableTools.length, activeRentals),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: GearSearchBar(
                      controller: _searchCtrl,
                      onSubmitted: (q) => _openToolListing(query: q),
                      onFilterTap: () =>
                          _openToolListing(query: _searchCtrl.text),
                    ),
                  ),
                  _sectionHeader(
                    'Browse Categories',
                    action: 'See all',
                    onAction: () => _openToolListing(),
                  ),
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
                        onTap: () => _openToolListing(
                          category: sampleCategories[i].name,
                        ),
                      ),
                    ),
                  ),
                  _quickStatsRow(
                    availableCount: _tools.where((t) => t.isAvailable).length,
                    rentalsCount: activeRentals,
                    bookingsCount: _bookings.length,
                  ),
                  _sectionHeader(
                    'Available Tools',
                    action: 'View all',
                    onAction: () => _openToolListing(),
                  ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 780
                            ? 3
                            : (constraints.maxWidth >= 420 ? 2 : 1);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: availableTools.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 260,
                          ),
                          itemBuilder: (_, i) => DashboardToolCard(
                            tool: availableTools[i],
                            onViewDetails: () =>
                                _openToolDetails(availableTools[i]),
                          ),
                        );
                      },
                    ),
                  _sectionHeader(
                    'My Rentals & Bookings',
                    action: 'Manage',
                    onAction: () => setState(() => _currentTab = 2),
                  ),
                  _recentBookingsSection(),
                  _sectionHeader(
                    'Recent Activities',
                    action: 'Notifications',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NotificationScreen()),
                    ).then((_) => _loadDashboardData()),
                  ),
                  _recentActivitiesSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerBar(UserModel user, int unreadCount) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GearShare',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                Text(
                  user.location,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
                ),
              ],
            ),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotificationScreen()),
                  ).then((_) => _loadDashboardData());
                },
                icon: const Icon(Icons.notifications_none_rounded,
                    color: AppTheme.textDark),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => setState(() => _currentTab = 3),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.primaryLight,
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'G',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomeBanner(
      UserModel user, int availableCount, int activeRentals) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [user.role.color, AppTheme.primaryDark],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, ${user.name}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${user.role.label} Dashboard • $availableCount tools ready nearby • $activeRentals active rental(s)',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStatsRow({
    required int availableCount,
    required int rentalsCount,
    required int bookingsCount,
  }) {
    Widget statCard(
        String value, String label, IconData icon, VoidCallback onTap) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: [
                Icon(icon, color: AppTheme.primary, size: 22),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          statCard('$availableCount', 'Available Tools',
              Icons.handyman_outlined, () => _openToolListing()),
          const SizedBox(width: 10),
          statCard('$rentalsCount', 'My Rentals', Icons.schedule_rounded,
              () => setState(() => _currentTab = 2)),
          const SizedBox(width: 10),
          statCard('$bookingsCount', 'My Bookings', Icons.receipt_long_outlined,
              () => setState(() => _currentTab = 2)),
        ],
      ),
    );
  }

  Widget _recentBookingsSection() {
    if (_bookings.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppTheme.primary),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'No active bookings yet. Pick a tool to get started!',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
              ),
            ),
            TextButton(
              onPressed: () => _openToolListing(),
              child: const Text('Explore'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _bookings.take(3).length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final b = _bookings[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              const Icon(Icons.build_circle, color: AppTheme.primary, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.toolName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    Text(
                      '${DateFormatter.formatDate(b.rentalDate)} → ${DateFormatter.formatDate(b.returnDate)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
              Text(
                '₹${b.totalPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _recentActivitiesSection() {
    if (_notifications.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Text(
          'Your booking confirmations, rental reminders, and return alerts will appear here.',
          style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _notifications.take(3).length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final n = _notifications[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              const Icon(Icons.notifications_active_outlined,
                  color: AppTheme.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    Text(
                      n.message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
              Text(
                DateFormatter.timeAgo(n.createdAt),
                style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(String title,
      {String? action, VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          if (action != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
