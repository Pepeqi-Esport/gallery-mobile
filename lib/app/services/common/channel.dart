import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:streams_channel/streams_channel.dart';

class const GalleryMethodChannel(super.name) extends MethodChannel {
  static bool kDebug = false;

  @override
  Future<T?> invokeMethod<T>(String method, [arguments]) {
    if (kDebug) {
      debugPrint('$runtimeType platform call channel=$name method=$method arguments=$arguments');
    }
    return super.invokeMethod(method, arguments);
  }
}

class GalleryStreamsChannel(super.name) extends StreamsChannel {
  @override
  Stream receiveBroadcastStream([arguments]) {
    if (GalleryMethodChannel.kDebug) {
      debugPrint('$runtimeType platform call channel=$name arguments=$arguments');
    }
    return super.receiveBroadcastStream(arguments);
  }
}

class GalleryChannels {
  static const geocoding = 'codenameryuu.gallery/geocoding';
  static const mediaSession = 'codenameryuu.gallery/media_session';
  static const metadataFetch = 'codenameryuu.gallery/metadata_fetch';

  static const _all = <MethodChannel>[
    GalleryMethodChannel(geocoding),
    GalleryMethodChannel(mediaSession),
    GalleryMethodChannel(metadataFetch),
  ];

  static MethodChannel byName(String name) => _all.firstWhere((v) => v.name == name);
}
