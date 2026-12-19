import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  final Color blue = const Color(0xff0755E9);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FF),
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: user == null
          ? const Center(child: Text('Please login first.'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .collection('bookings')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong.'));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.airplane_ticket_outlined,
                          size: 75,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'No bookings yet',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Your booked flights will appear here.'),
                      ],
                    ),
                  );
                }

                final bookings = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final data = bookings[index].data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.flight, color: blue),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    data['airline'] ?? 'Airline',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Text(
                                  'BOOKED',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 25),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                flightPlace(
                                  data['from'] ?? '',
                                  data['departureTime'] ?? '',
                                ),
                                Icon(
                                  Icons.flight_takeoff,
                                  color: blue,
                                  size: 28,
                                ),
                                flightPlace(
                                  data['to'] ?? '',
                                  data['arrivalTime'] ?? '',
                                ),
                              ],
                            ),
                            const Divider(height: 25),
                            Text('Date: ${data['date'] ?? 'Not set'}'),
                            const SizedBox(height: 8),
                            Text(
                              'Passenger: ${data['passengerName'] ?? 'Not set'}',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Price: \$${data['price'] ?? '0'}',
                              style: TextStyle(
                                color: blue,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget flightPlace(String city, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          city,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(time, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
