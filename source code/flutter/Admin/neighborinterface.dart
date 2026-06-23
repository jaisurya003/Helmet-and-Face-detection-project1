import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:womenss/widgets/Admin/salary.dart';
import 'Loginn.dart';
import 'attendance.dart';


class SafetyAdminDashboard extends StatefulWidget {
  final String? email;
  final String? name;
  final String? contact;
  final String? siteLocation;
  final String? uid;

  const SafetyAdminDashboard({
    Key? key,
    this.name,
    this.email,
    this.contact,
    this.siteLocation,
    this.uid,
  }) : super(key: key);

  @override
  State<SafetyAdminDashboard> createState() => _SafetyAdminDashboardState();
}

class _SafetyAdminDashboardState extends State<SafetyAdminDashboard> {
  int _currentIndex = 0;
  bool _isLoading = false;

  final List<Widget> _pages = [
    SafetyAdminDashboard(),
    Attendance(),
    SalaryDetailsPage(),
    /*SafetyTrainingPage(),
    SiteInspectionsPage(),
    SafetyReportsPage(),*/
    SizedBox(),
  ];

  void _onTabTapped(int index) {
    if (index == 3) {
      _logout();
    } else {
      setState(() {
        _currentIndex = index;
      });
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => _pages[index]),
      );
    }
  }

  Future<void> _logout() async {
    setState(() => _isLoading = true);
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => AdminLoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // Safety Header
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0052CC), Color(0xFF1A73E8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "SAFETY COMMAND CENTER",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Icon(Icons.security, color: Colors.white),
                        )
                      ],
                    ),
                    SizedBox(height: 15),
                    Text(
                      "Welcome, ${widget.name ?? 'Safety Officer'}",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "Site: ${widget.siteLocation ?? 'Not assigned'}",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),

                  ],
                ),
              ),
            ),

            // Safety Metrics
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _safetyMetric("0", "Incidents Today", Colors.green),
                  _safetyMetric("3", "Active Reports", Colors.orange),
                  _safetyMetric("12", "Safety Checks", Colors.blue),
                  _safetyMetric("100%", "Compliance", Colors.green),
                ],
              ),
            ),

            // Quick Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "QUICK ACTIONS",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                      letterSpacing: 1.1,
                    ),
                  ),
                  SizedBox(height: 15),
                  Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    children: [
                      _quickActionTile(Icons.report, "New Report", Color(0xFF0052CC)),
                      _quickActionTile(Icons.warning_amber, "Attendance", Colors.red),
                      _quickActionTile(Icons.construction, "Salary", Colors.amber),

                    ],
                  ),
                ],
              ),
            ),

            // Recent Alerts
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "RECENT ALERTS",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                            letterSpacing: 1.1,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text("View All"),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Expanded(
                      child: ListView(
                        children: [
                          _alertItem("Unsafe scaffolding", "High", Colors.red),
                          _alertItem("PPE violation", "Medium", Colors.orange),
                          _alertItem("Safety training overdue", "Low", Colors.blue),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Color(0xFF0052CC),
        unselectedItemColor: Colors.grey,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 10,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.warning), label: "Attendance"),
          BottomNavigationBarItem(icon: Icon(Icons.construction), label: "Salary Details"),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: "Logout"),
        ],
      ),
    );
  }

  Widget _safetyMetric(String value, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _quickActionTile(IconData icon, String label, Color color, {bool isLogout = false}) {
    return GestureDetector(
      onTap: () {
        if (isLogout) {
          _logout();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("$label action initiated")),
          );
        }
      },
      child: Container(
        width: 80,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _alertItem(String title, String priority, Color priorityColor) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: priorityColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.warning, color: priorityColor),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("2 hours ago"),
        trailing: Chip(
          label: Text(
            priority,
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
          backgroundColor: priorityColor,
        ),
      ),
    );
  }
}