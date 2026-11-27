import 'package:dio/dio.dart';
import '../models/event_today_scans_model.dart';
import '../models/event_pass_scan_response_model.dart';
import '../models/event_check_in_response_model.dart';
import '../models/active_event_model.dart';
import '../models/event_student_search_model.dart';
import '../models/event_issue_walk_in_model.dart';
import '../models/event_pass_applications_model.dart';
import '../utils/api_url.dart';
import '../utils/dio_client.dart';

class EventService{
  Future<EventTodayScansModel> getEventTodayScans() async {
    try {
      print("--- START GET EVENT TODAY SCANS ---");
      print("URL: ${ApiUrls.eventTodayScans}");
      final response = await DioClient.dio.get(ApiUrls.eventTodayScans);
      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200) {
        return EventTodayScansModel.fromJson(response.data);
      } else {
        throw "Failed to load event today scans (Status: ${response.statusCode})";
      }
    } on DioException catch (e) {
      print("EVENT TODAY SCANS DIO ERROR: ${e.message}");
      print("EVENT TODAY SCANS DIO RESPONSE: ${e.response?.data}");
      throw DioClient.getErrorMessage(e, "Failed to fetch event today scans");
    } catch (e) {
      print("EVENT TODAY SCANS GENERAL ERROR: $e");
      throw "An unexpected error occurred while fetching event today scans: $e";
    }
  }

  Future<EventPassScanResponseModel> scanEventPass({
    String? qrPayload,
    String? qrCode,
    String? passNumber,
    String? token,
    String? gateName,
  }) async {
    try {
      print("--- START POST SCAN EVENT PASS ---");
      print("URL: ${ApiUrls.eventScanPass}");

      final Map<String, dynamic> body = {};
      if (qrPayload != null && qrPayload.isNotEmpty) {
        body["qr_payload"] = qrPayload;
      }
      if (qrCode != null && qrCode.isNotEmpty) {
        body["qr_code"] = qrCode;
      }
      if (passNumber != null && passNumber.isNotEmpty) {
        body["pass_number"] = passNumber;
      }
      if (token != null && token.isNotEmpty) {
        body["token"] = token;
      }
      if (gateName != null && gateName.isNotEmpty) {
        body["gate_name"] = gateName;
      }

      final response = await DioClient.dio.post(
        ApiUrls.eventScanPass,
        data: body,
      );
      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      return EventPassScanResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      print("SCAN EVENT PASS DIO ERROR: ${e.message}");
      print("SCAN EVENT PASS DIO RESPONSE: ${e.response?.data}");
      if (e.response?.data != null && e.response?.data is Map<String, dynamic>) {
        return EventPassScanResponseModel.fromJson(e.response!.data);
      }
      throw DioClient.getErrorMessage(e, "Failed to scan pass");
    } catch (e) {
      print("SCAN EVENT PASS GENERAL ERROR: $e");
      throw "An unexpected error occurred while scanning pass: $e";
    }
  }

  Future<EventCheckInResponseModel> checkInEventPass({
    required int passId,
    required List<int> attendeeIds,
    String? gateName,
    String? remarks,
  }) async {
    try {
      print("--- START POST CHECK-IN EVENT PASS ---");
      print("URL: ${ApiUrls.eventCheckInPass}");

      final Map<String, dynamic> body = {
        "pass_id": passId,
        "attendee_ids": attendeeIds,
      };
      if (gateName != null && gateName.isNotEmpty) {
        body["gate_name"] = gateName;
      }
      if (remarks != null && remarks.isNotEmpty) {
        body["remarks"] = remarks;
      }

      print("BODY: $body");

      final response = await DioClient.dio.post(
        ApiUrls.eventCheckInPass,
        data: body,
      );
      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      return EventCheckInResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      print("CHECK-IN EVENT PASS DIO ERROR: ${e.message}");
      print("CHECK-IN EVENT PASS DIO RESPONSE: ${e.response?.data}");
      if (e.response?.data != null && e.response?.data is Map<String, dynamic>) {
        return EventCheckInResponseModel.fromJson(e.response!.data);
      }
      throw DioClient.getErrorMessage(e, "Failed to check in event pass");
    } catch (e) {
      print("CHECK-IN EVENT PASS GENERAL ERROR: $e");
      throw "An unexpected error occurred while checking in event pass: $e";
    }
  }

  Future<ActiveEventModel> getActiveEvents() async {
    try {
      print("--- START GET ACTIVE EVENTS ---");
      print("URL: ${ApiUrls.activeEvents}");
      final response = await DioClient.dio.get(ApiUrls.activeEvents);
      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200) {
        return ActiveEventModel.fromJson(response.data);
      } else {
        throw "Failed to load active events (Status: ${response.statusCode})";
      }
    } on DioException catch (e) {
      print("ACTIVE EVENTS DIO ERROR: ${e.message}");
      print("ACTIVE EVENTS DIO RESPONSE: ${e.response?.data}");
      throw DioClient.getErrorMessage(e, "Failed to fetch active events");
    } catch (e) {
      print("ACTIVE EVENTS GENERAL ERROR: $e");
      throw "An unexpected error occurred while fetching active events: $e";
    }
  }

  Future<EventStudentSearchModel> searchEventStudents({
    required dynamic eventId,
    required String query,
    dynamic classId,
    dynamic sectionId,
    int? limit,
  }) async {
    try {
      print("--- START GET SEARCH EVENT STUDENTS ---");
      final Map<String, dynamic> params = {
        "event_id": eventId,
        "query": query,
      };
      if (classId != null) params["class_id"] = classId;
      if (sectionId != null) params["section_id"] = sectionId;
      if (limit != null) params["limit"] = limit;

      print("URL: ${ApiUrls.eventSearchStudents}");
      print("PARAMS: $params");

      final response = await DioClient.dio.get(
        ApiUrls.eventSearchStudents,
        queryParameters: params,
      );

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200) {
        return EventStudentSearchModel.fromJson(response.data);
      } else {
        throw "Failed to search event students (Status: ${response.statusCode})";
      }
    } on DioException catch (e) {
      print("SEARCH EVENT STUDENTS DIO ERROR: ${e.message}");
      print("SEARCH EVENT STUDENTS DIO RESPONSE: ${e.response?.data}");
      throw DioClient.getErrorMessage(e, "Failed to search event students");
    } catch (e) {
      print("SEARCH EVENT STUDENTS GENERAL ERROR: $e");
      throw "An unexpected error occurred while searching event students: $e";
    }
  }

  Future<Map<String, dynamic>> storeEventEntry({
    required dynamic eventId,
    required dynamic studentId,
    Map<String, dynamic>? extraData,
  }) async {
    try {
      print("--- START POST STORE EVENT ENTRY ---");
      final Map<String, dynamic> body = {
        "event_id": eventId,
        "student_id": studentId,
      };
      if (extraData != null) {
        body.addAll(extraData);
      }

      print("URL: ${ApiUrls.eventStoreEntry}");
      print("BODY: $body");

      final response = await DioClient.dio.post(
        ApiUrls.eventStoreEntry,
        data: body,
      );

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          return response.data;
        }
        return {"success": true, "message": "Entry created successfully"};
      } else {
        throw "Failed to create entry (Status: ${response.statusCode})";
      }
    } on DioException catch (e) {
      print("STORE EVENT ENTRY DIO ERROR: ${e.message}");
      print("STORE EVENT ENTRY DIO RESPONSE: ${e.response?.data}");
      throw DioClient.getErrorMessage(e, "Failed to create event entry");
    } catch (e) {
      print("STORE EVENT ENTRY GENERAL ERROR: $e");
      throw "An unexpected error occurred while creating entry: $e";
    }
  }

  Future<EventIssueWalkInResponseModel> issueWalkInPass(EventIssueWalkInRequest request) async {
    try {
      print("--- START POST ISSUE WALK-IN PASS ---");
      print("URL: ${ApiUrls.eventIssueWalkIn}");

      final Map<String, dynamic> map = {
        "event_id": request.eventId,
        "student_id": request.studentId,
        "auto_approve": request.autoApprove ? "true" : "false",
        "auto_checkin": request.autoCheckin ? "true" : "false",
        "gate_name": request.gateName ?? "main gate",
        "remarks": request.remarks ?? "Walk-in entry issued at gate",
        "attendees": request.attendees.length.toString(),
      };

      for (int i = 0; i < request.attendees.length; i++) {
        final att = request.attendees[i];
        map["attendees[$i][person_type]"] = att.personType;
        map["attendees[$i][name]"] = att.name;
        map["attendees[$i][mobile_no]"] = att.mobileNo;
        if (att.whatsappNo != null && att.whatsappNo!.isNotEmpty) {
          map["attendees[$i][whatsapp_no]"] = att.whatsappNo;
        }
        if (att.aadhaarNumber != null && att.aadhaarNumber!.isNotEmpty) {
          map["attendees[$i][aadhaar_number]"] = att.aadhaarNumber;
        }
        if (att.photoFile != null) {
          final String fileName = att.photoFile!.path.split('/').last;
          map["attendees[$i][photo]"] = await MultipartFile.fromFile(
            att.photoFile!.path,
            filename: fileName,
          );
        } else if (att.existingPhotoPath != null && att.existingPhotoPath!.isNotEmpty) {
          map["attendees[$i][existing_photo_path]"] = att.existingPhotoPath;
        }
      }

      final formData = FormData.fromMap(map);
      print("FORM DATA MAP: $map");

      final response = await DioClient.dio.post(
        ApiUrls.eventIssueWalkIn,
        data: formData,
      );

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return EventIssueWalkInResponseModel.fromJson(response.data);
      } else {
        throw "Failed to issue walk-in pass (Status: ${response.statusCode})";
      }
    } on DioException catch (e) {
      print("ISSUE WALK-IN PASS DIO ERROR: ${e.message}");
      print("ISSUE WALK-IN PASS DIO RESPONSE: ${e.response?.data}");
      if (e.response?.data != null && e.response?.data is Map<String, dynamic>) {
        return EventIssueWalkInResponseModel.fromJson(e.response!.data);
      }
      throw DioClient.getErrorMessage(e, "Failed to issue walk-in pass");
    } catch (e) {
      print("ISSUE WALK-IN PASS GENERAL ERROR: $e");
      throw "An unexpected error occurred while issuing walk-in pass: $e";
    }
  }

  Future<EventPassApplicationsResponseModel> getEventPassApplications({
    required dynamic eventId,
    int? page,
    int? perPage,
    String? status,
    String? search,
  }) async {
    try {
      print("--- START GET EVENT PASS APPLICATIONS ---");
      final Map<String, dynamic> params = {
        "event_id": eventId,
      };
      if (page != null) params["page"] = page;
      if (perPage != null) params["per_page"] = perPage;
      if (status != null && status.isNotEmpty) params["status"] = status;
      if (search != null && search.isNotEmpty) params["search"] = search;

      print("URL: ${ApiUrls.eventPassApplications}");
      print("PARAMS: $params");

      final response = await DioClient.dio.get(
        ApiUrls.eventPassApplications,
        queryParameters: params,
      );

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200) {
        return EventPassApplicationsResponseModel.fromJson(response.data);
      } else {
        throw "Failed to load pass applications (Status: ${response.statusCode})";
      }
    } on DioException catch (e) {
      print("PASS APPLICATIONS DIO ERROR: ${e.message}");
      print("PASS APPLICATIONS DIO RESPONSE: ${e.response?.data}");
      throw DioClient.getErrorMessage(e, "Failed to fetch pass applications");
    } catch (e) {
      print("PASS APPLICATIONS GENERAL ERROR: $e");
      throw "An unexpected error occurred while fetching pass applications: $e";
    }
  }

  Future<Map<String, dynamic>> updatePassStatus({
    required dynamic passId,
    required String action,
    String? remarks,
  }) async {
    try {
      print("--- START POST UPDATE PASS STATUS ---");
      final Map<String, dynamic> data = {
        "pass_id": passId,
        "action": action,
        if (remarks != null && remarks.isNotEmpty) "remarks": remarks,
      };

      print("URL: ${ApiUrls.eventUpdatePassStatus}");
      print("DATA: $data");

      final response = await DioClient.dio.post(
        ApiUrls.eventUpdatePassStatus,
        data: data,
      );

      print("RESPONSE STATUS: ${response.statusCode}");
      print("RESPONSE DATA: ${response.data}");

      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
      return {"success": true, "message": "Pass status updated successfully."};
    } on DioException catch (e) {
      print("UPDATE PASS STATUS DIO ERROR: ${e.message}");
      print("UPDATE PASS STATUS DIO RESPONSE: ${e.response?.data}");
      if (e.response?.data != null && e.response?.data is Map<String, dynamic>) {
        return e.response!.data as Map<String, dynamic>;
      }
      throw DioClient.getErrorMessage(e, "Failed to update pass status");
    } catch (e) {
      print("UPDATE PASS STATUS GENERAL ERROR: $e");
      throw "An unexpected error occurred while updating pass status: $e";
    }
  }
}
