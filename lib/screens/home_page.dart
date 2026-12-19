import 'package:flutter/material.dart';

import 'search_page.dart';
import 'bookings_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final blue = const Color(0xff0755E9);

  String from = 'Mogadishu (MGQ)';
  String to = 'Dubai (DXB)';
  DateTime date = DateTime.now();
  int page = 0;

  void swap() {
    setState(() {
      final temp = from;
      from = to;
      to = temp;
    });
  }

  Future<void> pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (selected != null) {
      setState(() => date = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final mobile = width < 600;

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FF),
      body: page == 0
          ? home(mobile, width)
          : page == 1
          ? const SearchPage()
          : page == 2
          ? const BookingsPage()
          : ProfilePage(),

      bottomNavigationBar: NavigationBar(
        height: 65,
        selectedIndex: page,
        onDestinationSelected: (i) {
          setState(() => page = i);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.airplane_ticket),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget home(bool mobile, double width) {
    final contentWidth = mobile ? width : 850.0;

    return SingleChildScrollView(
      child: Center(
        child: SizedBox(
          width: contentWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: mobile ? 190 : 280,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?w=1200',
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.withOpacity(.6),
                            Colors.transparent,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            Text(
                              'SkyVoyage ✈',
                              style: TextStyle(
                                fontSize: mobile ? 21 : 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () {
                                setState(() => page = 3);
                              },
                              icon: const Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.all(mobile ? 14 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book Your Flight',
                      style: TextStyle(
                        fontSize: mobile ? 22 : 27,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xff10245C),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: EdgeInsets.all(mobile ? 12 : 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: blue.withOpacity(.12),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          field(Icons.flight_takeoff, 'From', from, swap),
                          const Divider(),
                          field(Icons.flight_land, 'To', to, swap),
                          const Divider(),
                          field(
                            Icons.calendar_month,
                            'Departure Date',
                            '${date.day}/${date.month}/${date.year}',
                            pickDate,
                          ),
                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            height: mobile ? 47 : 52,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                setState(() => page = 1);
                              },
                              icon: const Icon(Icons.search),
                              label: const Text('Search Flights'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Popular Destinations',
                      style: TextStyle(
                        fontSize: mobile ? 19 : 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: destination(
                            'Dubai',
                            'UAE',
                            'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=500',
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: destination(
                            'London',
                            'UK',
                            'https://images.unsplash.com/photo-1513635269975-59663e0ac1ad?w=500',
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: destination(
                            'Paris',
                            'France',
                            'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=500',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget field(IconData icon, String title, String value, VoidCallback action) {
    return InkWell(
      onTap: action,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: const Color(0xffEAF1FF),
              child: Icon(icon, color: blue, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.keyboard_arrow_down, color: blue),
          ],
        ),
      ),
    );
  }

  Widget destination(String city, String country, String image) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: SizedBox(
        height: 125,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.blueGrey,
                child: const Icon(Icons.location_city, color: Colors.white),
              ),
            ),
            Container(
              alignment: Alignment.bottomLeft,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(.75), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    country,
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
