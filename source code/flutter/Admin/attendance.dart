import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';


import 'neighborinterface.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(Attendance());
}

class Attendance extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agriculture Monitor',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: DataSync(

      ),
    );
  }
}

class DataSync extends StatefulWidget {

  @override
  _DataSyncState createState() => _DataSyncState();
}

class _DataSyncState extends State<DataSync> {
  final DatabaseReference sourceRef = FirebaseDatabase.instance.ref('Boat');
  final DatabaseReference safetyRef = FirebaseDatabase.instance.ref('NO-Mask');
  final DatabaseReference targetRef = FirebaseDatabase.instance.ref('attendance');
  Map<String, dynamic> monitoringData = {};
  List<Map<String, dynamic>> healthRecords = [];
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startDataSync();
    listenToHealthRecords();
    listenToMonitorData();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startDataSync() {
    timer = Timer.periodic(Duration(seconds: 120), (timer) async {
      await fetchDataAndSave();
    });
  }

  Future<void> fetchDataAndSave() async {
    try {
      // Fetch data from 'Boat' reference
      DataSnapshot boatSnapshot = await sourceRef.get();
      String direction = 'Unknown';
      String username = 'Unknown';

      if (boatSnapshot.exists) {
        Map<dynamic, dynamic> boatData = boatSnapshot.value as Map<dynamic, dynamic>;
        direction = boatData['DIRECTION']?.toString() ?? 'Unknown';
        username = boatData['USERNAME']?.toString() ?? 'Unknown'; // Assuming 'USERNAME' exists in database
      }

      // Fetch data from 'safetyRef' reference
      DataSnapshot safetySnapshot = await safetyRef.get();
      List<String> safetyViolations = [];

      if (safetySnapshot.exists) {
        Map<dynamic, dynamic> safetyData = safetySnapshot.value as Map<dynamic, dynamic>;
        safetyViolations = safetyData.values.map((e) => e.toString()).toList();
      }

      // Get current date
      DateTime now = DateTime.now();
      String currentDate = "${now.year}-${now.month}-${now.day}"; // YYYY-MM-DD format

      // Check if an entry already exists for the same username and date in the 'salary' database
      DatabaseReference salaryRef = FirebaseDatabase.instance.ref('salary');
      DataSnapshot salarySnapshot = await salaryRef.orderByChild("date").equalTo(currentDate).get();

      bool duplicateExists = false;

      if (salarySnapshot.exists) {
        Map<dynamic, dynamic> salaryData = salarySnapshot.value as Map<dynamic, dynamic>;
        for (var entry in salaryData.values) {
          if (entry['username'] == username) {
            duplicateExists = true;
            break;
          }
        }
      }

      if (!duplicateExists) {
        // Prepare new data object for 'salary' database
        Map<String, dynamic> salaryData = {
          'username': username,
          'date': currentDate,
          'status': 'active',
        };

        await salaryRef.push().set(salaryData);
        print('Salary data saved: $salaryData');
      } else {
        print('Duplicate entry for $username on $currentDate. Skipping save.');
      }

      // Prepare new data object for 'attendance' database
      Map<String, dynamic> newData = {
        'name': direction,
        'status': 'active',
        'safety_violations': safetyViolations,
        'timestamp': now.toIso8601String(),
      };

      await targetRef.push().set(newData);
      print('Attendance data saved: $newData');

    } catch (e) {
      print('Error fetching data: $e');
    }
  }


  void listenToHealthRecords() {
    targetRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        setState(() {
          healthRecords = data.values
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
              .cast<Map<String, dynamic>>();
        });
      }
    });
  }

  void listenToMonitorData() {
    sourceRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        setState(() {
          monitoringData = data.map((key, value) => MapEntry(key, value.toString()));
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        bool shouldClose = await _showExitConfirmationDialog();
        if (shouldClose) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SafetyAdminDashboard(

              ),
            ),
          );
        }
        return shouldClose;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Attendance Monitor'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Live Attendance Data (Latest)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            healthRecords.isNotEmpty
                ? Column(
              children: [
                Text(
                  'Name: ${healthRecords.last['name']}',
                  style: TextStyle(fontSize: 16),
                ),
                /* Text(
                  'NIR: ${healthRecords.last['nir']}',
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  'Temperature: ${healthRecords.last['temperature']}°C',
                  style: TextStyle(fontSize: 16),
                ),*/
              ],
            )
                : Text('No live data available'),

            Expanded(
              child: ListView.builder(
                itemCount: healthRecords.length,
                itemBuilder: (context, index) {
                  var record = healthRecords[index];
                  return ListTile(
                    title: Text('Record at ${record['timestamp']}'),
                    subtitle: Text(
                      'Name: ${record['name']}', // Ensure this line is correctly formatted

                    ),
                  );
                },
              ),
            ),

            monitoringData.isNotEmpty
                ? Column(
              children: [
                Text(
                  'Name: ${monitoringData['DIRECTION'] ?? 'N/A'}',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            )
                : Text('No data available from monitor database'),

          ],
        ),
      ),
    );
  }

  Future<bool> _showExitConfirmationDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Exit'),
        content: Text('Are you sure you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Yes'),
          ),
        ],
      ),
    ) ?? false;
  }
}
