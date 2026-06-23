import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ViewHistoryPage extends StatefulWidget {
  @override
  _RequestsPageState createState() => _RequestsPageState();
}

class _RequestsPageState extends State<ViewHistoryPage> {
  final DatabaseReference ordersRef =
  FirebaseDatabase.instance.reference().child('orders');
  final DatabaseReference studentsRef =
  FirebaseDatabase.instance.reference().child('students');

  String? currentUserUKey;

  @override
  void initState() {
    super.initState();
    _fetchCurrentUserUKey();
  }

  Future<void> _fetchCurrentUserUKey() async {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      setState(() {
        currentUserUKey = userId;
      });
    }
  }

  Future<Map<dynamic, dynamic>?> _fetchStudentDetails(String userId) async {
    DatabaseEvent event = await studentsRef.child(userId).once();
    return event.snapshot.value != null
        ? Map<dynamic, dynamic>.from(event.snapshot.value as Map)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.orange.shade100],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<DatabaseEvent>(
          stream: ordersRef.onValue,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
              return Center(
                  child: Text('No Food Requests Found',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)));
            }

            var ordersMap = snapshot.data!.snapshot.value as Map<dynamic, dynamic>?;
            List<Map<dynamic, dynamic>> ordersList = [];

            ordersMap?.forEach((key, value) {
              if (value['userId'] == currentUserUKey && value['status'] == 'accepted') {
                ordersList.add(value);
              }
            });

            return ordersList.isEmpty
                ? Center(
                child: Text('No Food Requests Found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))
                : ListView.builder(
              itemCount: ordersList.length,
              itemBuilder: (context, index) {
                var order = ordersList[index];
                String userId = order['userId'];

                return FutureBuilder<Map<dynamic, dynamic>?>(
                  future: _fetchStudentDetails(userId),
                  builder: (context, studentSnapshot) {
                    var studentData = studentSnapshot.data;

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 5,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: LinearGradient(
                            colors: [Colors.blue.shade200, Colors.blueAccent],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.all(16),
                          leading: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(Icons.fastfood, color: Colors.blueAccent),
                          ),
                          title: Text(
                            order['foodName'] ?? '',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Price: ${order['price'] ?? ''}',
                                  style: TextStyle(color: Colors.white70)),
                              Text('Status: ${order['status'] ?? ''}',
                                  style: TextStyle(color: Colors.white70)),
                              if (studentData != null) ...[
                                SizedBox(height: 5),
                                Text('Student: ${studentData['name'] ?? ''}',
                                    style: TextStyle(color: Colors.white)),
                                Text('Phone: ${studentData['phone'] ?? ''}',
                                    style: TextStyle(color: Colors.white70)),
                                Text('University: ${studentData['university'] ?? ''}',
                                    style: TextStyle(color: Colors.white70)),
                              ],
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              /*_updateOrderStatus(order['orderId']);*/
                            },
                            child: Text('Buyed', style: TextStyle(color: Colors.black)),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _updateOrderStatus(String orderId) {
    ordersRef.child(orderId).update({'status': 'accepted'}).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order Accepted')),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status')),
      );
    });
  }
}
