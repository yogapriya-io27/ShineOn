import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/features/booking/domain/wash_booking.dart';
import 'package:shineon_car_wash/features/booking/presentation/booking_screen.dart';
import 'package:shineon_car_wash/features/bookings/presentation/bookings_screen.dart';
import 'package:shineon_car_wash/features/home/presentation/home_screen.dart';
import 'package:shineon_car_wash/features/profile/presentation/profile_screen.dart';
import 'package:shineon_car_wash/features/services/domain/car_wash_service.dart';
import 'package:shineon_car_wash/features/services/presentation/services_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  final List<WashBooking> _bookings = [];

  void _openBooking({CarWashService? service}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BookingScreen(
          initialService: service,
          onBookingCreated: (booking) {
            setState(() => _bookings.insert(0, booking));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onBookNow: () => _openBooking(),
        onBookService: (service) => _openBooking(service: service),
        onViewServices: () => setState(() => _selectedIndex = 1),
      ),
      ServicesScreen(onBook: (service) => _openBooking(service: service)),
      BookingsScreen(bookings: _bookings, onBookNow: () => _openBooking()),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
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
