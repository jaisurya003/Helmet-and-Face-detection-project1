import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class SalaryDetailsPage extends StatefulWidget {
  @override
  _SalaryDetailsPageState createState() => _SalaryDetailsPageState();
}

class _SalaryDetailsPageState extends State<SalaryDetailsPage> {
  final DatabaseReference salaryRef = FirebaseDatabase.instance.ref('salary');
  List<Map<String, dynamic>> salaryRecords = [];
  List<Map<String, dynamic>> filteredRecords = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchSalaryData();
  }

  void fetchSalaryData() {
    salaryRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        List<Map<String, dynamic>> tempList = data.values
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        setState(() {
          salaryRecords = tempList;
          filteredRecords = tempList;
        });
      }
    });
  }

  void filterSalaryRecords(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredRecords = salaryRecords;
      } else {
        filteredRecords = salaryRecords
            .where((record) => record['username']
            .toLowerCase()
            .contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Salary Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search Employee',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: filterSalaryRecords,
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: filteredRecords.length,
                itemBuilder: (context, index) {
                  var record = filteredRecords[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      title: Text('Employee: ${record['username']}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Date: ${record['date']}'),
                          Text('Status: ${record['status']}'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
