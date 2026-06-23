import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:womenss/widgets/user/viewfoods.dart';

import 'history.dart';
import 'orderrequests.dart';

class StudentHomePage extends StatefulWidget {
  final String? email;
  final String? name;
  final String? student_id;
  final String? university;
  final String? phone;
  final String? ukey;
  final String? location;

  const StudentHomePage({
    Key? key,
    this.name,
    this.email,
    this.student_id,
    this.university,
    this.phone,
    this.ukey,
    this.location,
  }) : super(key: key);

  @override
  _StudentHomePageState createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  bool _isLogoutLoading = false;
  int _currentIndex = 0;

  late List<Widget> _pages; // Declare without initializing

  @override
  void initState() {
    super.initState();
    _pages = [

      ViewFoodsPage(
       /* name: widget.name,
        email: widget.email,
        student_id: widget.student_id,
        university: widget.university,
        location: widget.location,
        phone: widget.phone,
        ukey: widget.ukey,*/
      ),
      DeliveryStatusPage(
/*
        name: widget.name,
        email: widget.email,
        student_id: widget.student_id,
        university: widget.university,
        location: widget.location,
        phone: widget.phone,
        ukey: widget.ukey,*/

      ),
      ViewHistoryPage(

       /* name: widget.name,
        email: widget.email,
        student_id: widget.student_id,
        university: widget.university,
        location: widget.location,
        phone: widget.phone,
        ukey: widget.ukey,*/

      ),
    ];
  }

  Future<void> _logout() async {
    setState(() => _isLogoutLoading = true);
    await FirebaseAuth.instance.signOut();
    setState(() => _isLogoutLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Campus Eats'),
        backgroundColor: Colors.cyan,
        centerTitle: true,
        actions: [
          IconButton(
            icon: _isLogoutLoading
                ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
                : Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: [

          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: 'View Foods'),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: 'Delivery'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}


