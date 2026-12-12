import 'package:flutter/material.dart';

import 'explore_screen.dart';
import 'my_trips_screen.dart';

/// Bottom navigation between the two main tabs: Explore and My Trips.
/// (The Detail screen is pushed on top with Navigator.)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps both tabs alive: the search text and the scroll
      // position of Explore are not lost when you visit My Trips.
      body: IndexedStack(
        index: _index,
        children: const [ExploreScreen(), MyTripsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.public), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.luggage), label: 'My Trips'),
        ],
      ),
    );
  }
}
