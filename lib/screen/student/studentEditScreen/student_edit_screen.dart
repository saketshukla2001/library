import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get_storage/get_storage.dart';
import 'package:library_managment/data/controller/libraryInfo/library_info_controller.dart';
import 'package:library_managment/data/controller/libraryInfo/create_hall_controller.dart';
import 'package:library_managment/data/controller/plan/get_plan_controller.dart';
import 'package:library_managment/data/controller/student/student_controller.dart';
import 'package:library_managment/utils/app_constant.dart';
import 'package:library_managment/utils/colors.dart';

import '../../../data/model/student/student_model.dart';
import '../../../data/seat_locker/seat_locker_controller.dart';

class StudentEditScreen extends StatefulWidget {
  final String studentId;

  const StudentEditScreen({super.key, required this.studentId});

  @override
  State<StudentEditScreen> createState() => _StudentEditScreenState();
}

class _StudentEditScreenState extends State<StudentEditScreen> {
  // GetX controllers (single instance each)
  final StudentController studentController = Get.put(StudentController());
  final CreateHallController hallController = Get.put(CreateHallController());
  final GetPlanController getPlanController = Get.put(GetPlanController());
  final LibraryInfoController libraryController = Get.put(
    LibraryInfoController(),
  );
  final SeatLockerController seatLockerController =
      Get.find<SeatLockerController>();

  final _formKey = GlobalKey<FormState>();

  // --- Controllers ---
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController middleNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController altPhoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController parentPhoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController paidAmountController = TextEditingController();

  // --- Dropdown selections ---
  String? gender;
  String? idProof;
  int? originalLockerId;
  File? studentPhoto;
  File? idImage;
  final ImagePicker picker = ImagePicker();
  int? originalSeatId;
  String? selectedHall;
  String? selectedSeat;
  String? selectedSeatHallId;
  dynamic selectedPlan;
  int? selectedHallId;
  int? selectedLockerId;
  String? selectedLockerNumber;

  int? selectedSeatId;

  // --- Payment ---
  String selectedStatus = "Pending";
  Worker? _studentWorker;

  // --- Vendor (if needed) ---
  final box = GetStorage();
  dynamic vendorId;

  // prefill guard
  bool _didPrefill = false;
  String? studentPhotoUrl;
  String? idImageUrl;

  @override
  void initState() {
    super.initState();

    /// Listen for student data once
    _studentWorker = ever<StudentModel?>(
      studentController.selectedStudent,
      (_) => _prefillFromModel(),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      /// 1️⃣ Fetch student
      final id = int.tryParse(widget.studentId) ?? 0;
      await studentController.getStudentById(id);

      /// 2️⃣ Load halls + plans + library
      await Future.wait([
        hallController.fetchHalls(),
        getPlanController.fetchPlans(),
        libraryController.fetchLibraries(),
      ]);

      final s = studentController.selectedStudent.value;

      if (s != null && s.hallId != null) {
        final hallId = int.parse(s.hallId.toString());

        /// 3️⃣ Load seats + lockers for this hall
        await seatLockerController.setHall(hallId);

        /// 4️⃣ Set selected hall
        selectedHallId = hallId;
        selectedSeatHallId = s.hallId.toString();

        /// 5️⃣ Set selected seat
        selectedSeatId = int.tryParse(s.seatId.toString());
        selectedSeat = s.seat?.seatName;
        originalSeatId = selectedSeatId;

        /// 6️⃣ Set selected locker
        selectedLockerId = int.tryParse(s.lockerId.toString());
        selectedLockerNumber = s.locker?.lockerNumber;
        originalLockerId = selectedLockerId;

        debugPrint("🎯 Loaded Seat ID: $selectedSeatId");
        debugPrint("🎯 Loaded Locker ID: $selectedLockerId");

        setState(() {});
      }

      /// 7️⃣ Prefill rest form
      _prefillFromModel();
    });
  }

  @override
  void dispose() {
    _studentWorker?.dispose();
    super.dispose();
  }

  void _tryPrefillOnce() {
    if (_didPrefill) return;

    final dynamic s = studentController.student.value;
    if (s == null) return;

    // name split
    final name = (s.name ?? s['name'] ?? '').toString();
    final parts = name.trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (parts.isNotEmpty) firstNameController.text = parts.first;
    if (parts.length == 2) {
      lastNameController.text = parts[1];
    } else if (parts.length >= 3) {
      middleNameController.text = parts.sublist(1, parts.length - 1).join(' ');
      lastNameController.text = parts.last;
    }

    gender = (s.gender ?? s['gender'])?.toString();
    idProof = (s.idProof ?? s['idProof'])?.toString();

    dobController.text = (s.dob ?? s['dob'] ?? '').toString();
    phoneController.text = (s.phone ?? s['phone'] ?? '').toString();
    altPhoneController.text = (s.altPhone ?? s['altPhone'] ?? '').toString();
    emailController.text = (s.email ?? s['email'] ?? '').toString();
    parentPhoneController.text =
        (s.parentPhone ?? s['parentPhone'] ?? '').toString();
    addressController.text = (s.address ?? s['address'] ?? '').toString();

    // hall/seat
    selectedHall = (s.hallName ?? s['hallName'] ?? s['hall'])?.toString();
    selectedSeat = (s.seat ?? s['seat'])?.toString();
    selectedSeatHallId = (s.hallId ?? s['hall_id'] ?? s['hallId'])?.toString();

    // dates (accept both yyyy-MM-dd and dd/MM/yyyy)
    startDateController.text =
        (s.enrollmentDate ?? s['enrollment_date'] ?? s['startDate'] ?? '')
            .toString();
    expiryDateController.text =
        (s.expiryDate ?? s['expiry_date'] ?? '').toString();

    // plan
    final planName = (s.subscriptionName ?? s['planName'] ?? '').toString();
    final planPrice = (s.price ?? s['planPrice'] ?? 0);
    if (planName.isNotEmpty) {
      selectedPlan = {'name': planName, 'price': planPrice};
    }

    // payment
    paidAmountController.text =
        (s.paidAmount ?? s['paidAmount'] ?? '').toString();
    selectedStatus =
        (s.paymentStatus ?? s['paymentStatus'] ?? 'Pending').toString();

    // remote image urls (optional preview)
    // If you also store file paths locally, map them here
    // studentPhoto / idImage left as null unless you download to file.

    // default hall if none
    if (selectedHall == null && hallController.halls.isNotEmpty) {
      selectedHall = hallController.halls.first.hallName;
      selectedSeatHallId = hallController.halls.first.id.toString();
    }

    _didPrefill = true;
    setState(() {});
  }

  void _prefillFromModel() {
    if (_didPrefill) return;
    final s = studentController.selectedStudent.value;
    if (s == null) return;

    // Name split
    final parts =
        (s.name ?? '').trim().split(' ').where((e) => e.isNotEmpty).toList();
    if (parts.isNotEmpty) firstNameController.text = parts.first;
    if (parts.length == 2) {
      lastNameController.text = parts[1];
    } else if (parts.length >= 3) {
      middleNameController.text = parts.sublist(1, parts.length - 1).join(' ');
      lastNameController.text = parts.last;
    }

    emailController.text = s.email ?? '';
    phoneController.text = s.phone ?? '';
    gender = (s.gender ?? '').isEmpty ? null : s.gender;
    idProof = (s.idName ?? '').isEmpty ? null : s.idName;
    addressController.text = s.address ?? '';
    dobController.text = _isoToUi(s.dob);
    startDateController.text = _isoToUi(s.enrollmentDate);
    expiryDateController.text = _isoToUi(s.expiryDate);

    selectedSeat = s.seat?.seatName ?? '';
    selectedSeatId = int.tryParse(s.seatId.toString());
    selectedLockerId = int.tryParse(s.lockerId.toString());
    selectedSeatHallId = (s.hallId ?? '').toString();

    // Hall infer from "Hall A-02" -> "Hall A"
    if ((selectedHall == null || selectedHall!.isEmpty) &&
        (selectedSeat ?? '').contains('-')) {
      selectedHall = selectedSeat!.split('-').first.trim();
    }
    // Fallback by hall id
    if ((selectedHall == null || selectedHall!.isEmpty) &&
        hallController.halls.isNotEmpty) {
      final byId = hallController.halls.firstWhereOrNull(
        (h) => h.id.toString() == selectedSeatHallId,
      );
      selectedHall = byId?.hallName ?? selectedHall;
    }
    print("Current Seat ID: ${s.seat?.id}");
    print("Selected Seat ID: $selectedSeatId");

    paidAmountController.text = s.paidAmount ?? '';
    selectedStatus =
        (s.paymentStatus ?? '').isEmpty ? 'Pending' : s.paymentStatus!;

    // Network images
    final base = AppConstat.baseUrl;
    if ((s.profileImage ?? '').isNotEmpty)
      studentPhotoUrl = '$base/storage/${s.profileImage}';
    if ((s.idImage ?? '').isNotEmpty) idImageUrl = '$base/storage/${s.idImage}';

    // Final fallback hall
    if ((selectedHall == null || selectedHall!.isEmpty) &&
        hallController.halls.isNotEmpty) {
      selectedHall = hallController.halls.first.hallName;
      selectedSeatHallId = hallController.halls.first.id.toString();
    }

    _didPrefill = true;
    setState(() {});
  }

  // ------------- HELPERS -------------
  Future<void> _pickImage(bool isStudentPhoto) async {
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      setState(() {
        if (isStudentPhoto) {
          studentPhoto = File(pickedFile.path);
        } else {
          idImage = File(pickedFile.path);
        }
      });
    }
  }

  Color _seatColor(String status) {
    switch (status) {
      case "available":
        return Colors.green;
      case "occupied":
        return Colors.red;
      case "onhold":
        return Colors.orange;
      case "selected":
        return Colors.blue;
      default:
        return Colors.grey.shade300;
    }
  }

  File? _toFile(dynamic path) {
    if (path == null) return null;
    final file = File(path.toString());
    return file.existsSync() ? file : null;
  }

  String _isoToUi(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  String _toApiDate(String? v) {
    if (v == null || v.trim().isEmpty) return '';
    final s = v.trim();

    // UI format: dd/MM/yyyy
    if (s.contains('/')) {
      try {
        final p = s.split('/');
        final dd = int.parse(p[0]);
        final mm = int.parse(p[1]);
        final yy = int.parse(p[2]);
        final d = DateTime(yy, mm, dd);
        return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      } catch (_) {
        /* fallthrough */
      }
    }

    // ISO or yyyy-MM-dd or yyyy-MM-ddTHH:mm:ssZ
    try {
      final d = DateTime.parse(s);
      return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return s; // last resort (so you can see server error if still wrong)
    }
  }

  Map<String, dynamic> _composePayload() {
    final fullName = [
      firstNameController.text.trim(),
      middleNameController.text.trim(),
      lastNameController.text.trim(),
    ].where((e) => e.isNotEmpty).join(' ');

    return {
      "student": {
        "name": fullName,
        "middleName": middleNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "dob": dobController.text.trim(),
        "gender": gender,
        "phone": phoneController.text.trim(),
        "altPhone": altPhoneController.text.trim(),
        "email": emailController.text.trim(),
        "parentPhone": parentPhoneController.text.trim(),
        "idProof": idProof,
        "address": addressController.text.trim(),
        "studentPhoto": studentPhoto?.path,
        "idImage": idImage?.path,
      },
      "hallName": selectedHall,
      "seat_id": selectedSeatId,
      "hall_id": selectedHallId,
      "planName":
          selectedPlan is Map ? selectedPlan['name'] : selectedPlan?.name,
      "planPrice":
          selectedPlan is Map
              ? (selectedPlan['price'] ?? 0)
              : selectedPlan?.price ?? 0,
      "enrollment_date": startDateController.text.trim(),
      "expiry_date": expiryDateController.text.trim(),
      "paidAmount": paidAmountController.text.trim(),
      "paymentStatus": selectedStatus,
    };
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final missing = <String>[];
    if (firstNameController.text.trim().isEmpty &&
        lastNameController.text.trim().isEmpty)
      missing.add("Name");
    if (emailController.text.trim().isEmpty) missing.add("Email");
    if (phoneController.text.trim().isEmpty) missing.add("Phone");
    if (selectedPlan == null) missing.add("Plan");

    final apiEnroll = _toApiDate(startDateController.text);
    final apiExpiry = _toApiDate(expiryDateController.text);

    if (apiEnroll.isEmpty || apiExpiry.isEmpty) {
      Get.snackbar("Invalid Date", "Please select valid Start/Expiry dates");
      return;
    }

    if (missing.isNotEmpty) {
      Get.snackbar(
        "Missing Fields ⚠️",
        "Please fill: ${missing.join(', ')}",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    final payload = _composePayload();

    // 🔥 DEBUG PRINTS
    print("----------- UPDATE STUDENT DATA -----------");
    print("Student ID: ${widget.studentId}");
    print("Payload: $payload");
    print("Enrollment Date: $apiEnroll");
    print("Expiry Date: $apiExpiry");
    print("Selected Seat: $selectedSeat");
    print("Selected Seat Id : $selectedSeatId");
    print("Selected Locker Id : $selectedLockerId");
    print("Selected Hall ID: $selectedSeatHallId");
    print("-------------------------------------------");

    await studentController.updateStudent(
      id: int.parse(widget.studentId),
      name: payload['student']['name'],
      email: payload['student']['email'],
      phone: payload['student']['phone'],
      address: payload['student']['address'],
      gender: payload['student']['gender'],
      enrollmentDate: apiEnroll,
      expiryDate: apiExpiry,
      totalAmount: payload['planPrice'].toString(),
      paidAmount: payload['paidAmount'],
      paymentStatus: payload['paymentStatus'],
      hallId: payload['hall_id']!.toString(),
      seat: payload['seat_id']!.toString(),
      idName: payload['student']['idProof'] ?? "",
      subscriptionName: payload['planName'],
      profileImage: studentPhoto,
      idImage: idImage,
      lockerId: selectedLockerId.toString(),

    );

    if (studentController.message.value.isNotEmpty) {
      Get.snackbar(
        "Updated 🎉",
        studentController.message.value,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      if (mounted) Navigator.pop(context, true);
    } else if (studentController.error.value.isNotEmpty) {
      print("Error : ${studentController.error.value}");
      Get.snackbar(
        "Error ❌",
        studentController.error.value,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // listen to student details and prefill when available (one-time)
    _tryPrefillOnce();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: const Text(
          'Edit Student',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final hallsLoading = hallController.isLoading.value;
          final plansLoading = getPlanController.isLoading.value;

          final halls = hallController.halls;
          if (selectedHall == null && halls.isNotEmpty) {
            selectedHall = halls.first.hallName;
            selectedSeatHallId = halls.first.id.toString();
          }

          final currentHall =
              halls.isNotEmpty
                  ? halls.firstWhere(
                    (h) => h.hallName == selectedHall,
                    orElse: () => halls.first,
                  )
                  : null;
          final totalSeats = currentHall?.totalSeats ?? 0;
          final plans = getPlanController.subscriptionPlans;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Student Details'),
                  _input(
                    label: 'First Name *',
                    controller: firstNameController,
                    required: true,
                  ),
                  _input(
                    label: 'Middle Name',
                    controller: middleNameController,
                  ),
                  _input(
                    label: 'Last Name *',
                    controller: lastNameController,
                    required: true,
                  ),

                  _dateField(
                    label: 'Date of Birth *',
                    controller: dobController,
                  ),
                  const SizedBox(height: 20),
                  _dropdown(
                    label: 'Gender *',
                    value: gender,
                    items: const ['Male', 'Female'],
                    onChanged: (v) => setState(() => gender = v),
                  ),
                  const SizedBox(height: 8),

                  _upload(
                    label: 'Upload ID Proof Image',
                    file: idImage,
                    networkUrl: idImageUrl,
                    onTap: () => _pickImage(false),
                  ),
                  SizedBox(height: 20),

                  _input(
                    label: 'Primary Phone *',
                    controller: phoneController,
                    required: true,
                  ),
                  _input(
                    label: 'Alternate Phone',
                    controller: altPhoneController,
                  ),
                  _input(
                    label: 'Email Address *',
                    controller: emailController,
                    required: true,
                  ),
                  _input(
                    label: 'Parent/Guardian Phone',
                    controller: parentPhoneController,
                  ),

                  _dropdown(
                    label: 'Identity Proof',
                    value: idProof,
                    items: const ['Aadhaar', 'PAN', 'Voter ID'],
                    onChanged: (v) => setState(() => idProof = v),
                  ),

                  _upload(
                    label: 'Upload Student Photo',
                    file: studentPhoto,
                    networkUrl: studentPhotoUrl,
                    onTap: () => _pickImage(true),
                  ),
                  SizedBox(height: 20),

                  _input(
                    label: 'Residential Address *',
                    controller: addressController,
                    maxLines: 2,
                    required: true,
                  ),

                  const SizedBox(height: 16),
                  _sectionTitle('Seat & Dates'),

                  /// -------------------- HALL CHIPS --------------------
                  if (hallsLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (halls.isEmpty)
                    const Text('No Hall Found')
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children:
                            halls.map((hall) {
                              final isSelected = selectedHallId == hall.id;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(hall.hallName),
                                  selected: isSelected,
                                  selectedColor: Colors.blue,
                                  labelStyle: TextStyle(
                                    color:
                                        isSelected
                                            ? Colors.white
                                            : Colors.black,
                                  ),
                                  onSelected: (_) async {
                                    setState(() {
                                      selectedHallId = hall.id;
                                      selectedHall = hall.hallName;

                                      selectedSeat = null;
                                      selectedSeatId = null;

                                      // 🔥 locker reset
                                      selectedLockerId = null;
                                      selectedLockerNumber = null;
                                    });

                                    /// 🔥 load seats + lockers for this hall
                                    await seatLockerController.setHall(hall.id);
                                  },
                                ),
                              );
                            }).toList(),
                      ),
                    ),

                  const SizedBox(height: 10),

                  /// -------------------- LEGEND --------------------
                  Row(
                    children: const [
                      _Legend(color: Colors.green, label: 'Available'),
                      SizedBox(width: 12),
                      _Legend(color: Colors.red, label: 'Occupied'),
                      SizedBox(width: 12),
                      _Legend(color: Colors.blue, label: 'Selected'),
                    ],
                  ),

                  const SizedBox(height: 12),

                  /// -------------------- REAL SEAT GRID (API BASED) --------------------
                  Obx(() {
                    if (seatLockerController.isSeatsLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (seatLockerController.seats.isEmpty) {
                      return const Text("No seats found");
                    }

                    /// 🔥 Sort seats by number (S-1, S-2, S-3...)
                    final seats = [...seatLockerController.seats];
                    seats.sort((a, b) {
                      final aNum =
                          int.tryParse(a.seatName.split('-').last) ?? 0;
                      final bNum =
                          int.tryParse(b.seatName.split('-').last) ?? 0;
                      return aNum.compareTo(bNum);
                    });

                    return GridView.builder(
                      itemCount: seats.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            childAspectRatio: 1,
                          ),
                      itemBuilder: (context, index) {
                        final seat = seats[index];

                        /// 🎯 Seat Color Logic
                        Color color;

                        if (seat.id == selectedSeatId) {
                          color = Colors.blue;
                        } else if (seat.id == originalSeatId &&
                            selectedSeatId != originalSeatId) {
                          color = Colors.green;
                        } else if (seat.isOccupied) {
                          color = Colors.red;
                        } else {
                          color = Colors.green;
                        }

                        return GestureDetector(
                          onTap:
                              (seat.isOccupied && seat.id != originalSeatId)
                                  ? null
                                  : () {
                                    setState(() {
                                      selectedSeatId = seat.id;
                                      selectedSeat = seat.seatName;
                                      selectedSeatHallId =
                                          seat.hallId.toString();
                                    });

                                    debugPrint(
                                      "🪑 Selected Seat: ${seat.seatName} (ID: ${seat.id})",
                                    );
                                  },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Text(
                                seat.seatName,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),

                  const SizedBox(height: 24),

                  /// -------------------- LOCKERS TITLE --------------------
                  const Text(
                    "Lockers",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  /// -------------------- LOCKERS GRID --------------------
                  Obx(() {
                    if (seatLockerController.isLockersLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (seatLockerController.lockers.isEmpty) {
                      return const Center(child: Text("No lockers found"));
                    }

                    /// 🔥 Sort lockers (L-1, L-2, L-3...)
                    final lockers = [...seatLockerController.lockers];
                    lockers.sort((a, b) {
                      final aNum =
                          int.tryParse(a.lockerNumber.split('-').last) ?? 0;
                      final bNum =
                          int.tryParse(b.lockerNumber.split('-').last) ?? 0;
                      return aNum.compareTo(bNum);
                    });

                    return GridView.builder(
                      itemCount: lockers.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            childAspectRatio: 1,
                          ),
                      itemBuilder: (context, index) {
                        final locker = lockers[index];

                        /// 🎯 Locker Color Logic
                        Color color;

                        if (locker.id == selectedLockerId) {
                          color = Colors.blue;
                        } else if (locker.id == originalLockerId &&
                            selectedLockerId != originalLockerId) {
                          color = Colors.green;
                        } else if (locker.isBooked &&
                            locker.id != originalLockerId) {
                          color = Colors.red;
                        } else {
                          color = Colors.green;
                        }

                        return GestureDetector(
                          onTap:
                              (locker.isBooked && locker.id != originalLockerId)
                                  ? null
                                  : () {
                                    setState(() {
                                      selectedLockerId = locker.id;
                                      selectedLockerNumber =
                                          locker.lockerNumber;
                                    });

                                    debugPrint(
                                      "🧳 Selected Locker: ${locker.lockerNumber} (ID: ${locker.id})",
                                    );
                                  },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Text(
                                locker.lockerNumber,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),

                  const SizedBox(height: 20),
                  _dateField(
                    label: 'Start Date *',
                    controller: startDateController,
                  ),
                  const SizedBox(height: 20),
                  _dateField(
                    label: 'Expiry Date *',
                    controller: expiryDateController,
                  ),

                  const SizedBox(height: 16),
                  _sectionTitle('Subscription Plan'),

                  if (plansLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (plans.isEmpty)
                    const Text('No plans available')
                  else
                    Column(
                      children:
                          plans.map((plan) {
                            final isSelected =
                                (selectedPlan is Map
                                    ? (selectedPlan['name'] == plan.name)
                                    : (selectedPlan == plan));
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? Colors.blue
                                          : Colors.grey.shade300,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plan.name,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Price : ${plan.price}",
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  ElevatedButton(
                                    onPressed:
                                        () =>
                                            setState(() => selectedPlan = plan),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          isSelected
                                              ? Colors.redAccent
                                              : Colors.grey.shade300,
                                    ),
                                    child: Text(
                                      isSelected ? 'Selected' : 'Choose',
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                    ),

                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade100,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Due Today',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          selectedPlan == null
                              ? '₹ 0.00'
                              : '₹ ' +
                                  (selectedPlan is Map
                                      ? (selectedPlan['price'] ?? 0).toString()
                                      : (selectedPlan.price as num)
                                          .toStringAsFixed(2)),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  _sectionTitle('Payment'),

                  TextField(
                    controller: paidAmountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Paid Amount',
                      hintText: 'Enter amount paid by student',
                      prefixIcon: const Icon(Icons.currency_rupee),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Payment Status',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 20,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Pending',
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                    ],
                    onChanged:
                        (v) => setState(() => selectedStatus = v ?? 'Pending'),
                  ),

                  const SizedBox(height: 16),
                  _sectionTitle('Payment QR (from Library Info)'),
                  Obx(() {
                    if (libraryController.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (libraryController.errorMessage.isNotEmpty) {
                      return const Text('No QR Found');
                    }
                    final library =
                        libraryController.libraries.isNotEmpty
                            ? libraryController.libraries.first
                            : libraryController.library.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (library?.qr1 != null) ...[
                          Image.network(
                            '${AppConstat.baseUrl}${library!.qr1!}',
                            height: 220,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'QR Code 1',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                        if (library?.qr2 != null) ...[
                          const SizedBox(height: 12),
                          Image.network(
                            '${AppConstat.baseUrl}${library!.qr2!}',
                            height: 220,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'QR Code 2',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ],
                    );
                  }),

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      'Update',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ------------ REUSABLE WIDGETS -------------
  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 12),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
  );

  Widget _input({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    bool required = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator:
          required
              ? (v) =>
                  (v == null || v.trim().isEmpty) ? '$label is required' : null
              : null,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 12,
        ),
      ),
    ),
  );

  Widget _dropdown({
    required String label,
    required List<String> items,
    required String? value,
    required ValueChanged<String?> onChanged,
    bool required = false, // ✅ add this
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      value: value,
      validator:
          required
              ? (v) => (v == null || v.isEmpty) ? '$label is required' : null
              : null, // ✅ validation only if required
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    ),
  );

  Widget _upload({
    required String label,
    required VoidCallback onTap,
    File? file,
    String? networkUrl, // 👈 NEW
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.upload),
            label: Text(label),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 🔥 Preview priority: picked file > network image > nothing
          if (file != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                file,
                height: 140,
                width: 140,
                fit: BoxFit.cover,
              ),
            )
          else if (networkUrl != null && networkUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: GestureDetector(
                onTap: onTap, // tap image to replace
                child: Image.network(
                  networkUrl,
                  height: 140,
                  width: 140,
                  fit: BoxFit.cover,
                  // optional: graceful error/placeholder
                  errorBuilder:
                      (_, __, ___) => Container(
                        height: 140,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Preview unavailable'),
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dateField({
    required String label,
    required TextEditingController controller,
  }) => TextField(
    controller: controller,
    readOnly: true,
    onTap: () async {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(1900, 1),
        lastDate: DateTime(2100, 12),
      );
      if (picked != null) {
        controller.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      }
    },
    decoration: InputDecoration(
      labelText: label,
      hintText: 'DD/MM/YYYY',
      prefixIcon: const Icon(Icons.calendar_today),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 14, height: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
