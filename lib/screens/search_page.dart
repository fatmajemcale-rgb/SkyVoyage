import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final Color blue = const Color(0xff0755E9);

  String from = 'Mogadishu';
  String to = 'Dubai';

  DateTime date = DateTime.now();
  bool searched = false;
  bool booking = false;

  final List<String> cities = [
    'Mogadishu',
    'Hargeisa',
    'Garowe',
    'Bosaso',
    'Kismayo',
    'Galkayo',
    'Nairobi',
    'Addis Ababa',
    'Djibouti',
    'Dubai',
    'Abu Dhabi',
    'Doha',
    'Riyadh',
    'Jeddah',
    'Istanbul',
    'London',
    'Paris',
    'Cairo',
    'New York',
    'Toronto',
    'Kuala Lumpur',
    'Kampala',
    'Dar es Salaam',
    'Mombasa',
    'Johannesburg',
  ];

  final List<Map<String, dynamic>> flights = [
    {
      'airline': 'Ethiopian Airlines',
      'departureTime': '08:00 AM',
      'arrivalTime': '12:30 PM',
      'price': 350,
    },
    {
      'airline': 'Qatar Airways',
      'departureTime': '10:30 AM',
      'arrivalTime': '03:00 PM',
      'price': 420,
    },
    {
      'airline': 'Turkish Airlines',
      'departureTime': '02:00 PM',
      'arrivalTime': '07:30 PM',
      'price': 390,
    },
    {
      'airline': 'Emirates',
      'departureTime': '09:00 AM',
      'arrivalTime': '01:30 PM',
      'price': 500,
    },
    {
      'airline': 'Kenya Airways',
      'departureTime': '07:30 AM',
      'arrivalTime': '11:00 AM',
      'price': 280,
    },
    {
      'airline': 'Flydubai',
      'departureTime': '11:00 AM',
      'arrivalTime': '03:00 PM',
      'price': 320,
    },
    {
      'airline': 'Air Arabia',
      'departureTime': '01:00 PM',
      'arrivalTime': '05:00 PM',
      'price': 300,
    },
    {
      'airline': 'EgyptAir',
      'departureTime': '06:00 AM',
      'arrivalTime': '10:30 AM',
      'price': 370,
    },
    {
      'airline': 'Saudia',
      'departureTime': '04:00 PM',
      'arrivalTime': '08:30 PM',
      'price': 410,
    },
    {
      'airline': 'British Airways',
      'departureTime': '09:30 AM',
      'arrivalTime': '04:00 PM',
      'price': 650,
    },
    {
      'airline': 'RwandAir',
      'departureTime': '08:30 AM',
      'arrivalTime': '12:00 PM',
      'price': 290,
    },
    {
      'airline': 'Oman Air',
      'departureTime': '03:00 PM',
      'arrivalTime': '07:00 PM',
      'price': 400,
    },
    {
      'airline': 'KLM',
      'departureTime': '05:00 AM',
      'arrivalTime': '01:00 PM',
      'price': 700,
    },
    {
      'airline': 'Air France',
      'departureTime': '10:00 AM',
      'arrivalTime': '06:00 PM',
      'price': 680,
    },
    {
      'airline': 'Malaysia Airlines',
      'departureTime': '12:00 PM',
      'arrivalTime': '08:00 PM',
      'price': 550,
    },
  ];

  Future<void> pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date.isBefore(DateTime.now()) ? DateTime.now() : date,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (selected != null) {
      setState(() {
        date = selected;
        searched = false;
      });
    }
  }

  void searchFlights() {
    if (from == to) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('From and To cannot be the same!')),
      );
      return;
    }

    setState(() {
      searched = true;
    });
  }

  Future<void> bookFlight(Map<String, dynamic> flight) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please login first.')));
      return;
    }

    setState(() => booking = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('bookings')
          .add({
            'airline': flight['airline'],
            'from': from,
            'to': to,
            'date': '${date.day}/${date.month}/${date.year}',
            'departureTime': flight['departureTime'],
            'arrivalTime': flight['arrivalTime'],
            'price': flight['price'],
            'passengerName': user.displayName ?? user.email ?? 'Passenger',
            'status': 'Booked',
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Flight booked successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Booking failed: $e')));
    } finally {
      if (mounted) {
        setState(() => booking = false);
      }
    }
  }

  Widget cityField(
    String label,
    String value,
    IconData icon,
    Function(String?) change,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: blue),
        filled: true,
        fillColor: const Color(0xffF5F7FF),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      items: cities.map((city) {
        return DropdownMenuItem(value: city, child: Text(city));
      }).toList(),
      onChanged: change,
    );
  }

  Widget flightCard(Map<String, dynamic> flight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: blue.withOpacity(.08), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flight, color: blue, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  flight['airline'],
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const Divider(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    flight['departureTime'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(from),
                ],
              ),
              Icon(Icons.flight_takeoff, color: blue, size: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    flight['arrivalTime'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(to),
                ],
              ),
            ],
          ),

          const SizedBox(height: 15),

          Text('Date: ${date.day}/${date.month}/${date.year}'),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${flight['price']}',
                style: TextStyle(
                  color: blue,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton(
                onPressed: booking ? null : () => bookFlight(flight),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Book Now'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FF),
      appBar: AppBar(
        title: const Text(
          'Search Flights',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Find Your Flight',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xff10245C),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Choose your destination and travel date.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  cityField('From', from, Icons.flight_takeoff, (value) {
                    setState(() {
                      from = value!;
                      searched = false;
                    });
                  }),

                  const SizedBox(height: 12),

                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          final temp = from;
                          from = to;
                          to = temp;
                          searched = false;
                        });
                      },
                      icon: Icon(Icons.swap_vert_circle, color: blue, size: 35),
                    ),
                  ),

                  cityField('To', to, Icons.flight_land, (value) {
                    setState(() {
                      to = value!;
                      searched = false;
                    });
                  }),

                  const SizedBox(height: 18),

                  InkWell(
                    onTap: pickDate,
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xffF5F7FF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_month, color: blue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Departure Date',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${date.day}/${date.month}/${date.year}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, size: 16, color: blue),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: searchFlights,
                      icon: const Icon(Icons.search),
                      label: const Text('Search Flights'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            if (searched) ...[
              const Text(
                'Available Flights',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              ...flights.map((flight) => flightCard(flight)),
            ],
          ],
        ),
      ),
    );
  }
}
