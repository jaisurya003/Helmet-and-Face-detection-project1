import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'buy.dart';

class DeliveryStatusPage extends StatefulWidget {
  @override
  _DeliveryStatusPageState createState() => _DeliveryStatusPageState();
}

class _DeliveryStatusPageState extends State<DeliveryStatusPage> {
  final DatabaseReference _studentsRef = FirebaseDatabase.instance.ref().child('students');
  final DatabaseReference _foodRef = FirebaseDatabase.instance.ref().child('home_foods');
  final DatabaseReference _offersRef = FirebaseDatabase.instance.ref().child('offers');

  String? _location;
  String? _selectedLocation;
  String? _selectedDeliveryType;
  List<Map<String, dynamic>> _foodList = [];
  List<Map<String, dynamic>> _offersList = [];
  List<String> _locations = [];
  List<String> _deliveryTypes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserLocation();
    _fetchLocationsAndDeliveryTypes();
    _fetchOffers();
  }

  Future<void> _fetchUserLocation() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    DatabaseEvent event = await _studentsRef.child(user.uid).once();
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data != null && data.containsKey('location')) {
      setState(() {
        _location = data['location'];
        _selectedLocation = _location;
      });
    }
    _fetchFoods();
  }

  Future<void> _fetchLocationsAndDeliveryTypes() async {
    DatabaseEvent event = await _foodRef.once();
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data != null) {
      Set<String> locationsSet = {};
      Set<String> deliveryTypesSet = {};
      data.forEach((key, value) {
        locationsSet.add(value['location'] ?? '');
        deliveryTypesSet.add(value['deliveryType'] ?? '');
      });
      setState(() {
        _locations = locationsSet.toList();
        _deliveryTypes = deliveryTypesSet.toList();
      });
    }
  }

  Future<void> _fetchOffers() async {
    DatabaseEvent event = await _offersRef.once();
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    List<Map<String, dynamic>> loadedOffers = [];
    if (data != null) {
      data.forEach((key, value) {
        loadedOffers.add({
          'offerId': key,
          'title': value['title'] ?? 'Unknown Offer',
          'description': value['description'] ?? 'No description',
          'userId': value['userId'] ?? '',
        });
      });
    }
    setState(() {
      _offersList = loadedOffers;
    });
  }

  Future<void> _fetchFoods() async {
    setState(() => _isLoading = true);
    DatabaseEvent event = await _foodRef.once();
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    List<Map<String, dynamic>> loadedFoods = [];
    if (data != null) {
      data.forEach((key, value) {
        if ((_selectedLocation == null || value['location'] == _selectedLocation) &&
            (_selectedDeliveryType == null || value['deliveryType'] == _selectedDeliveryType)) {
          loadedFoods.add({
            'foodName': value['foodName'] ?? 'Unknown',
            'description': value['description'] ?? 'No description',
            'price': value['price'] ?? 'N/A',
            'contact': value['contact']?.toString() ?? 'N/A',
            'neighborId': value['neighborId']?.toString() ?? 'N/A',
            'deliveryType': value['deliveryType'] ?? 'Not specified',
          });
        }
      });
    }
    setState(() {
      _foodList = loadedFoods;
      _isLoading = false;
    });
  }

  void _navigateToFoodDetails(Map<String, dynamic> food) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodDetailsPage(food: food),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedLocation,
                    decoration: InputDecoration(labelText: "Select Location"),
                    items: _locations.map((loc) => DropdownMenuItem(value: loc, child: Text(loc))).toList(),
                    onChanged: (val) {
                      setState(() => _selectedLocation = val);
                      _fetchFoods();
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedDeliveryType,
                    decoration: InputDecoration(labelText: "Delivery Type"),
                    items: _deliveryTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                    onChanged: (val) {
                      setState(() => _selectedDeliveryType = val);
                      _fetchFoods();
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _foodList.isEmpty && _offersList.isEmpty
                ? Center(child: Text("No food or offers available for selected filters."))
                : ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: _foodList.length + _offersList.length,
              itemBuilder: (context, index) {
                if (index < _foodList.length) {
                  final food = _foodList[index];
                  return _buildFoodCard(food);
                } else {
                  final offer = _offersList[index - _foodList.length];
                  return _buildOfferCard(offer);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodCard(Map<String, dynamic> food) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      child: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(food['foodName'], style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orangeAccent)),
            SizedBox(height: 5),
            Text(food['description'], style: TextStyle(fontSize: 16, color: Colors.black54)),
            SizedBox(height: 5),
            Text("Contact: ${food['contact']}", style: TextStyle(fontSize: 16, color: Colors.black54)),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Price: ₹${food['price']}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
               /* Row(
                  children: [
                    Chip(label: Text(food['deliveryType'], style: TextStyle(color: Colors.white)), backgroundColor: Colors.blueAccent),
                    IconButton(icon: Icon(Icons.shopping_cart, color: Colors.orangeAccent), onPressed: () => _navigateToFoodDetails(food)),
                  ],
                ),*/
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard(Map<String, dynamic> offer) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      color: Colors.blueAccent,
      child: ListTile(
        title: Text(offer['title'], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Text(offer['description'], style: TextStyle(color: Colors.white70)),
      ),
    );
  }
}
