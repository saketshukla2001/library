import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:library_managment/screen/locker/create_locker.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/locker/get_create_locker_controller.dart';
import '../../data/model/locker/locker_model.dart';

class CreateLockerListScreen extends StatefulWidget {
  CreateLockerListScreen({super.key});

  @override
  State<CreateLockerListScreen> createState() => _CreateLockerListScreenState();
}

class _CreateLockerListScreenState extends State<CreateLockerListScreen> {
  final GetCreateLockerController controller = Get.put(GetCreateLockerController());

  // GetStorage instance
  final GetStorage _storage = GetStorage();

  // vendorId read from storage (may be null)
  String? vendorIdFromStorage;

  @override
  void initState() {
    super.initState();
    // read vendor id from storage and fetch lockers
    vendorIdFromStorage = _readVendorIdFromStorage();
    _loadData();
  }

  String? _readVendorIdFromStorage() {
    try {
      // replace 'vendor_id' with the actual key you use in storage if different
      final dynamic v = _storage.read('vendor_id');
      if (v == null) return null;
      return v.toString();
    } catch (e) {
      // ignore errors and return null
      return null;
    }
  }

  Future<void> _loadData() async {
    // call fetchLockers and wait so isLoading in controller shows up properly
    await controller.fetchLockers();
  }

  bool _matchesVendor(Locker locker, String filter) {
    if (filter.isEmpty) return true;

    // locker.vendorId may be String? (coerced in model), or null
    if (locker.vendorId != null && locker.vendorId!.isNotEmpty) {
      if (locker.vendorId == filter) return true;
      final a = int.tryParse(locker.vendorId!);
      final b = int.tryParse(filter);
      if (a != null && b != null) return a == b;
      return locker.vendorId!.toString() == filter;
    }

    // try checking hall vendor id if locker.vendorId absent
    try {
      final hallJson = locker.hall?.toJson();
      if (hallJson != null) {
        if (hallJson.containsKey('vendor_id')) {
          final hv = hallJson['vendor_id'];
          if (hv != null) {
            if (hv.toString() == filter) return true;
            final a = int.tryParse(hv.toString());
            final b = int.tryParse(filter);
            if (a != null && b != null) return a == b;
          }
        }
        if (hallJson.containsKey('vendorId')) {
          final hv = hallJson['vendorId'];
          if (hv != null) {
            if (hv.toString() == filter) return true;
            final a = int.tryParse(hv.toString());
            final b = int.tryParse(filter);
            if (a != null && b != null) return a == b;
          }
        }
      }
    } catch (_) {
      // ignore
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Locker List'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
        
          if (controller.errorMessage.isNotEmpty) {
            return Center(
              child: Text(
                controller.errorMessage.value,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
        
          // apply vendor filter if we have vendorIdFromStorage
          final String? vendorFilter = vendorIdFromStorage;
          final List<Locker> source = controller.lockers;
          final List<Locker> filtered = (vendorFilter == null || vendorFilter.isEmpty)
              ? source
              : source.where((l) => _matchesVendor(l, vendorFilter)).toList();
        
          if (filtered.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                await controller.fetchLockers();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                  Center(
                    child: Text(
                      vendorFilter == null || vendorFilter.isEmpty
                          ? 'No lockers found'
                          : 'No lockers found for vendor id: $vendorFilter',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }
        
          return RefreshIndicator(
            onRefresh: () async {
              await controller.fetchLockers();
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                Locker locker = filtered[index];
        
                final avatarText = (locker.code.isNotEmpty) ? locker.code[0].toUpperCase() : '?';
                final hallName = locker.hall?.hallName ?? locker.hall?.toJson()['hall_name']?.toString() ?? 'N/A';
        
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                      locker.status == 'vacant' ? Colors.green : Colors.red,
                      child: Text(
                        avatarText,
                        style: TextStyle(color: locker.status == 'vacant' ? Colors.black : Colors.white,),
                      ),
                    ),
                    title: Text(
                      locker.code,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Status: ${locker.status}\nHall: $hallName',
                      style: const TextStyle(fontSize: 13),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => controller.deleteLocker(locker.id),
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFFF3E0),
        child: const Icon(Icons.add),
        onPressed: () {
          Get.to(() => CreateLockerScreen());
        },
      ),
    );
  }
}
