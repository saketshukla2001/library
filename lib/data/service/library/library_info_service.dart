import 'dart:convert';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../model/libraryInfo/library_info_model.dart';

class LibraryInfoService {
  final box = GetStorage();

  /// ----------------- CREATE -----------------
  Future<Map<String, dynamic>> createLibrary({
    required String libraryName,
    required String startTime,
    required String endTime,
    required String address,
    required String city,
    required String locality,
    required String state,
    required String pincode,
    File? logo,
    File? photo,
    File? qr1,
    File? qr2,
  }) async {
    final url = Uri.parse(AppConstat.library);

    var request = http.MultipartRequest("POST", url);

    final token = box.read("auth_token");
    if (token != null && token.isNotEmpty) {
      request.headers["Authorization"] = "Bearer $token";
    }
    request.headers["Accept"] = "application/json";

    request.fields['library_name'] = libraryName;
    request.fields['start_time'] = startTime;
    request.fields['end_time'] = endTime;
    request.fields['address'] = address;
    request.fields['city'] = city;
    request.fields['locality'] = locality;
    request.fields['state'] = state;
    request.fields['pincode'] = pincode;

    if (logo != null) {
      request.files.add(await http.MultipartFile.fromPath('logo', logo.path));
    }
    if (photo != null) {
      request.files.add(await http.MultipartFile.fromPath('photo', photo.path));
    }
    if (qr1 != null) {
      request.files.add(await http.MultipartFile.fromPath('qr1', qr1.path));
    }
    if (qr2 != null) {
      request.files.add(await http.MultipartFile.fromPath('qr2', qr2.path));
    }

    final response = await request.send();
    final respStr = await response.stream.bytesToString();

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(respStr);
      return {
        "success": true,
        "message": data["message"],
        "data": LibraryInfoModel.fromJson(data["library"]),
      };
    } else {
      final error = jsonDecode(respStr);
      return {
        "success": false,
        "message": error["message"] ?? "Something went wrong",
      };
    }
  }

  /// ----------------- GET ALL -----------------
  Future<List<LibraryInfoModel>> getLibraries() async {
    final url = Uri.parse(AppConstat.library);
    final token = box.read("auth_token");

    final response = await http.get(
      url,
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body['success'] == true) {
        List data = body['libraries'];
        return data.map((e) => LibraryInfoModel.fromJson(e)).toList();
      }
    }
    throw Exception("Failed to load libraries");
  }


  Future<List<LibraryInfoModel>> fetchLibraries() async {
    final token = box.read("auth_token");
    final url = Uri.parse(AppConstat.library);

    print("📡 GET -> $url");
    print("🔐 Token -> $token");

    final response = await http.get(
      url,
      headers: {
        "Accept": "application/json",
        if (token != null && token.isNotEmpty)
          "Authorization": "Bearer $token",
      },
    );

    print("📨 Status Code -> ${response.statusCode}");
    print("📦 Response Body -> ${response.body}");

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);

      if (body['success'] == true) {
        List data = body['libraries'];
        print("✅ Libraries Count -> ${data.length}");
        return data.map((e) {
          print("📁 Library Item -> $e");
          return LibraryInfoModel.fromJson(e);
        }).toList();
      } else {
        print("⚠️ API Response Success False");
      }
    } else {
      print("❌ Failed Status: ${response.statusCode}");
    }

    throw Exception("Failed to fetch libraries");
  }



  Future<Map<String, dynamic>> updateLibrary({
    required int id,
    required String libraryName,
    required String startTime,
    required String endTime,
    required String address,
    required String city,
    required String locality,
    required String state,
    required String pincode,
    File? logo,
    File? photo,
    File? qr1,
    File? qr2,
  }) async {
    final token = box.read("auth_token");
    final url = Uri.parse("${AppConstat.library}/$id");

    print("📡 ===== UPDATE LIBRARY API CALL =====");
    print("➡️ URL: $url");
    print("➡️ METHOD: POST (with _method=PUT)");
    print("➡️ TOKEN: ${token != null ? 'Present ✅' : 'Missing ❌'}");

    final request = http.MultipartRequest("POST", url);

    if (token != null && token.isNotEmpty) {
      request.headers["Authorization"] = "Bearer $token";
    }
    request.headers["Accept"] = "application/json";

    request.fields["_method"] = "PUT";

    request.fields['library_name'] = libraryName;
    request.fields['start_time'] = startTime;
    request.fields['end_time'] = endTime;
    request.fields['address'] = address;
    request.fields['city'] = city;
    request.fields['locality'] = locality;
    request.fields['state'] = state;
    request.fields['pincode'] = pincode;

    print("📦 Payload Fields:");
    request.fields.forEach((k, v) => print("  $k: $v"));

    Future<void> addFile(String field, File? f) async {
      if (f != null) {
        final filename = f.path.split('/').last;
        print("📎 Attaching file [$field]: $filename");
        request.files.add(await http.MultipartFile.fromPath(field, f.path));
      } else {
        print("⚪ No file for field: $field");
      }
    }

    await addFile('logo', logo);
    await addFile('photo', photo);
    await addFile('qr1', qr1);
    await addFile('qr2', qr2);

    print("🚀 Sending request...");
    final streamed = await request.send();
    final resp = await streamed.stream.bytesToString();

    print("✅ Status Code: ${streamed.statusCode}");
    print("📩 Raw Response: $resp");

    if (streamed.statusCode == 200 || streamed.statusCode == 201) {
      try {
        final data = jsonDecode(resp);
        print("🟢 Decoded Response: $data");

        return {
          "success": true,
          "message": data["message"] ?? "Updated successfully",
          "data": LibraryInfoModel.fromJson(data["library"]),
        };
      } catch (e) {
        print("❌ JSON Decode Error: $e");
        return {"success": false, "message": "Invalid JSON response"};
      }
    } else {
      try {
        final err = jsonDecode(resp);
        print("🔴 Error Response: $err");
        return {"success": false, "message": err["message"] ?? "Update failed"};
      } catch (_) {
        print("❌ Non-JSON Error (${streamed.statusCode}): $resp");
        return {
          "success": false,
          "message": "Update failed (${streamed.statusCode})"
        };
      }
    }
  }



}

