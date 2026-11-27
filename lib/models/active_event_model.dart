bool? _parseBool(dynamic val) {
  if (val == null) return null;
  if (val is bool) return val;
  if (val is num) return val == 1;
  if (val is String) {
    final l = val.toLowerCase().trim();
    return l == 'true' || l == '1';
  }
  return false;
}

class ActiveEventModel {
  bool? success;
  List<ActiveEventItem>? data;
  LiveTelecast? topLevelLiveTelecast;

  ActiveEventModel({
    this.success,
    this.data,
    this.topLevelLiveTelecast,
  });

  factory ActiveEventModel.fromJson(dynamic json) {
    if (json is List) {
      return ActiveEventModel(
        success: true,
        data: json.map((e) => ActiveEventItem.fromJson(e as Map<String, dynamic>)).toList(),
      );
    }
    if (json is Map<String, dynamic>) {
      final listData = json['data'] ?? json['events'] ?? json['active_events'];

      LiveTelecast? topLt;
      if (json['live_telecast'] != null && json['live_telecast'] is Map<String, dynamic>) {
        topLt = LiveTelecast.fromJson(json['live_telecast'] as Map<String, dynamic>);
      }

      List<ActiveEventItem>? items;
      if (listData is List) {
        items = listData.map((e) => ActiveEventItem.fromJson(e as Map<String, dynamic>)).toList();
      }

      if (topLt != null) {
        items ??= [];
        if (items.isEmpty) {
          items.add(ActiveEventItem(
            id: 0,
            title: topLt.title ?? "Live Telecast",
            liveTelecast: topLt,
          ));
        } else {
          if (items.first.liveTelecast == null) {
            items.first.liveTelecast = topLt;
          }
        }
      }

      return ActiveEventModel(
        success: _parseBool(json['success']) ?? _parseBool(json['status']) ?? true,
        data: items,
        topLevelLiveTelecast: topLt,
      );
    }
    return ActiveEventModel(success: false, data: []);
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data?.map((e) => e.toJson()).toList(),
      'live_telecast': topLevelLiveTelecast?.toJson(),
    };
  }
}

class ActiveEventItem {
  int? id;
  String? eventCode;
  String? title;
  String? subTitle;
  String? venue;
  String? startDate;
  String? endDate;
  String? startTime;
  String? endTime;
  String? registrationDeadline;
  int? maxGuestsPerStudent;
  bool? requiresApproval;
  bool? requireAadhaar;
  bool? requirePhoto;
  bool? allowMultipleCheckins;
  String? bannerUrl;
  LiveTelecast? liveTelecast;

  ActiveEventItem({
    this.id,
    this.eventCode,
    this.title,
    this.subTitle,
    this.venue,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.registrationDeadline,
    this.maxGuestsPerStudent,
    this.requiresApproval,
    this.requireAadhaar,
    this.requirePhoto,
    this.allowMultipleCheckins,
    this.bannerUrl,
    this.liveTelecast,
  });

  factory ActiveEventItem.fromJson(Map<String, dynamic> json) {
    return ActiveEventItem(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? ''),
      eventCode: (json['event_code'] ?? json['eventCode'])?.toString(),
      title: json['title']?.toString(),
      subTitle: (json['sub_title'] ?? json['subTitle'])?.toString(),
      venue: json['venue']?.toString(),
      startDate: (json['start_date'] ?? json['startDate'])?.toString(),
      endDate: (json['end_date'] ?? json['endDate'])?.toString(),
      startTime: (json['start_time'] ?? json['startTime'])?.toString(),
      endTime: (json['end_time'] ?? json['endTime'])?.toString(),
      registrationDeadline: (json['registration_deadline'] ?? json['registrationDeadline'])?.toString(),
      maxGuestsPerStudent: json['max_guests_per_student'] is num
          ? (json['max_guests_per_student'] as num).toInt()
          : int.tryParse((json['max_guests_per_student'] ?? json['maxGuestsPerStudent'])?.toString() ?? ''),
      requiresApproval: _parseBool(json['requires_approval'] ?? json['requiresApproval']),
      requireAadhaar: _parseBool(json['require_aadhaar'] ?? json['requireAadhaar']),
      requirePhoto: _parseBool(json['require_photo'] ?? json['requirePhoto']),
      allowMultipleCheckins: _parseBool(json['allow_multiple_checkins'] ?? json['allowMultipleCheckins']),
      bannerUrl: (json['banner_url'] ?? json['bannerUrl'])?.toString(),
      liveTelecast: json['live_telecast'] != null && json['live_telecast'] is Map<String, dynamic>
          ? LiveTelecast.fromJson(json['live_telecast'] as Map<String, dynamic>)
          : (json['liveTelecast'] != null && json['liveTelecast'] is Map<String, dynamic>
              ? LiveTelecast.fromJson(json['liveTelecast'] as Map<String, dynamic>)
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_code': eventCode,
      'title': title,
      'sub_title': subTitle,
      'venue': venue,
      'start_date': startDate,
      'end_date': endDate,
      'start_time': startTime,
      'end_time': endTime,
      'registration_deadline': registrationDeadline,
      'max_guests_per_student': maxGuestsPerStudent,
      'requires_approval': requiresApproval,
      'require_aadhaar': requireAadhaar,
      'require_photo': requirePhoto,
      'allow_multiple_checkins': allowMultipleCheckins,
      'banner_url': bannerUrl,
      'live_telecast': liveTelecast?.toJson(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActiveEventItem &&
          runtimeType == other.runtimeType &&
          id != null &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class LiveTelecast {
  bool? isLive;
  String? youtubeUrl;
  String? youtubeVideoId;
  String? embedUrl;
  String? title;
  String? startedAt;
  String? endedAt;

  LiveTelecast({
    this.isLive,
    this.youtubeUrl,
    this.youtubeVideoId,
    this.embedUrl,
    this.title,
    this.startedAt,
    this.endedAt,
  });

  factory LiveTelecast.fromJson(Map<String, dynamic> json) {
    return LiveTelecast(
      isLive: _parseBool(json['is_live'] ?? json['isLive']),
      youtubeUrl: (json['youtube_url'] ?? json['youtubeUrl'])?.toString(),
      youtubeVideoId: (json['youtube_video_id'] ?? json['youtubeVideoId'])?.toString(),
      embedUrl: (json['embed_url'] ?? json['embedUrl'])?.toString(),
      title: json['title']?.toString(),
      startedAt: (json['started_at'] ?? json['startedAt'])?.toString(),
      endedAt: (json['ended_at'] ?? json['endedAt'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_live': isLive,
      'youtube_url': youtubeUrl,
      'youtube_video_id': youtubeVideoId,
      'embed_url': embedUrl,
      'title': title,
      'started_at': startedAt,
      'ended_at': endedAt,
    };
  }
}
