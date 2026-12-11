class AppUpdateModel {
  final int id;
  final String name;
  final String code;
  final String description;
  final String version;
  final String publishedDate;
  final String? androidFileUrl;
  final String? iosFileUrl;

  const AppUpdateModel({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.version,
    required this.publishedDate,
    this.androidFileUrl,
    this.iosFileUrl,
  });

  factory AppUpdateModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int parsedId;
    if (rawId is int) {
      parsedId = rawId;
    } else {
      parsedId = 0;
    }

    final rawName = json['name'];
    final String parsedName;
    if (rawName is String) {
      parsedName = rawName;
    } else {
      parsedName = '';
    }

    final rawCode = json['code'];
    final String parsedCode;
    if (rawCode is String) {
      parsedCode = rawCode;
    } else {
      parsedCode = '';
    }

    final rawDescription = json['description'];
    final String parsedDescription;
    if (rawDescription is String) {
      parsedDescription = rawDescription;
    } else {
      parsedDescription = '';
    }

    final rawVersion = json['version'];
    final String parsedVersion;
    if (rawVersion is String) {
      parsedVersion = rawVersion;
    } else {
      parsedVersion = '0.0.0';
    }

    final rawPublishedDate = json['published_date'];
    final String parsedPublishedDate;
    if (rawPublishedDate is String) {
      parsedPublishedDate = rawPublishedDate;
    } else {
      parsedPublishedDate = '';
    }

    final rawAndroidUrl = json['android_file_url'];
    final String? parsedAndroidUrl;
    if (rawAndroidUrl is String && rawAndroidUrl.isNotEmpty) {
      parsedAndroidUrl = rawAndroidUrl;
    } else {
      parsedAndroidUrl = null;
    }

    final rawIosUrl = json['ios_file_url'];
    final String? parsedIosUrl;
    if (rawIosUrl is String && rawIosUrl.isNotEmpty) {
      parsedIosUrl = rawIosUrl;
    } else {
      parsedIosUrl = null;
    }

    return AppUpdateModel(
      id: parsedId,
      name: parsedName,
      code: parsedCode,
      description: parsedDescription,
      version: parsedVersion,
      publishedDate: parsedPublishedDate,
      androidFileUrl: parsedAndroidUrl,
      iosFileUrl: parsedIosUrl,
    );
  }
}
