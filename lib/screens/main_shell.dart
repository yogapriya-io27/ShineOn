import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/screens/booking_screen.dart';
import 'package:shineon_car_wash/screens/bookings_screen.dart';
import 'package:shineon_car_wash/screens/home_screen.dart';
import 'package:shineon_car_wash/screens/profile_screen.dart';
import 'package:shineon_car_wash/screens/services_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/service_catalog.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    this.session,
    this.serviceBackend = defaultServiceBackend,
    super.key,
  });

  final AppSession? session;
  final ServiceBackend serviceBackend;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  final List<WashBooking> _guestBookings = [];
  List<CarWashService> _services = const [];
  bool _isLoadingServices = true;
  String? _servicesError;

  List<WashBooking> get _bookings =>
      widget.session?.isAuthenticated == true
          ? widget.session!.bookings
          : _guestBookings;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    setState(() {
      _isLoadingServices = true;
      _servicesError = null;
    });
    try {
      final services = await widget.serviceBackend.fetchServices();
      if (!mounted) return;
      setState(() {
        _services = services;
        _isLoadingServices = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _servicesError = 'Unable to load services right now.';
        _isLoadingServices = false;
      });
    }
  }

  void _openBooking({CarWashService? service}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BookingScreen(
          initialService: service,
          session: widget.session,
          onBookingCreated: (booking) {
            if (widget.session?.isAuthenticated == true) {
              widget.session!.addBooking(booking).then((_) {
                if (mounted) setState(() {});
              });
            } else {
              setState(() => _guestBookings.insert(0, booking));
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        userName: widget.session?.currentUser?.name,
        services: _services,
        isLoadingServices: _isLoadingServices,
        onBookNow: () => _openBooking(),
        onBookService: (service) => _openBooking(service: service),
        onViewServices: () => setState(() => _selectedIndex = 1),
        onViewBookings: () => setState(() => _selectedIndex = 2),
      ),
      ServicesScreen(
        services: _services,
        isLoading: _isLoadingServices,
        errorMessage: _servicesError,
        onRetry: _loadServices,
        onBook: (service) => _openBooking(service: service),
      ),
      BookingsScreen(bookings: _bookings, onBookNow: () => _openBooking()),
      ProfileScreen(session: widget.session),
    ];

    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.expanded;
    final content = IndexedStack(index: _selectedIndex, children: screens);

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.local_car_wash_outlined),
                  selectedIcon: Icon(Icons.local_car_wash_rounded),
                  label: Text('Services'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month_rounded),
                  label: Text('Bookings'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      body: content,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_car_wash_outlined),
            selectedIcon: Icon(Icons.local_car_wash_rounded),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Bookings',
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
