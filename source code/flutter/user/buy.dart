import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class FoodDetailsPage extends StatelessWidget {
  final Map<dynamic, dynamic> food;
  final DatabaseReference _ordersRef = FirebaseDatabase.instance.ref().child('orders');

  FoodDetailsPage({required this.food});

  Future<void> _placeOrder(BuildContext context) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please log in to place an order")));
      return;
    }

    String orderId = _ordersRef.push().key ?? DateTime.now().millisecondsSinceEpoch.toString();

    Map<String, dynamic> orderData = {
      'orderId': orderId,
      'userId': user.uid,
      'neighborId': food['neighborId'],
      'foodName': food['foodName'],
      'description': food['description'],
      'price': food['price'],
      'deliveryType': food['deliveryType'],
      'timestamp': DateTime.now().toIso8601String(),
      'status': 'request'
    };

    await _ordersRef.child(orderId).set(orderData);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Order placed successfully!")));

    Navigator.pop(context); // Go back to previous page after ordering
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(food['foodName'])),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(food['description'], style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text("Price: ₹${food['price']}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text("Delivery Type: ${food['deliveryType']}", style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _placeOrder(context),
                icon: Icon(Icons.shopping_cart),
                label: Text("Buy Now"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  textStyle: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
