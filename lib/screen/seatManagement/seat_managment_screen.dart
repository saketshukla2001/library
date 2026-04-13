import 'package:flutter/material.dart';

class SeatManagementScreen extends StatefulWidget {
  @override
  _SeatManagementScreenState createState() => _SeatManagementScreenState();
}

class _SeatManagementScreenState extends State<SeatManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Dummy hall data
  final List<String> halls = ["Hall 1", "Hall 2", "Hall 3", "Hall 4", "Hall 5"];

  // Dummy seat data
  final Map<String, List<Map<String, dynamic>>> hallSeats = {
    "Hall 1": List.generate(25, (index) => {"seat": "S${100 + index}", "status": "available"}),
    "Hall 2": List.generate(25, (index) => {"seat": "S${200 + index}", "status": "occupied"}),
    "Hall 3": List.generate(25, (index) => {"seat": "S${300 + index}", "status": "expiring"}),
    "Hall 4": List.generate(30, (index) {
      if (index % 5 == 0) {
        return {"seat": "S${400 + index}", "status": "occupied"};
      } else if (index % 7 == 0) {
        return {"seat": "S${400 + index}", "status": "expiring"};
      } else {
        return {"seat": "S${400 + index}", "status": "available"};
      }
    }),
    "Hall 5": List.generate(20, (index) => {"seat": "S${500 + index}", "status": "available"}),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: halls.length, vsync: this);
  }

  Color getSeatColor(String status) {
    switch (status) {
      case "occupied":
        return Colors.red;
      case "expiring":
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Seat Management"),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: halls.map((e) => Tab(text: e)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: halls.map((hall) {
          final seats = hallSeats[hall] ?? [];
          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$hall Seat Map",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: seats.length,
                    itemBuilder: (context, index) {
                      final seat = seats[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: getSeatColor(seat["status"]),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            seat["status"] == "available"
                                ? seat["seat"]
                                : "${seat["seat"]}\n(${seat["status"]})",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
