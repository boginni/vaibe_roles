import 'dart:convert';

abstract final class CloudPaths {
  static const jobs = 'jobs';
  static const radarState = 'radar/state';

  static String job(String jobId) => '$jobs/${documentId(jobId)}';

  static String owner(String uid) => 'owners/$uid';

  static String profile(String uid) => 'users/$uid/profile/main';

  static String tracked(String uid) => 'users/$uid/tracked';

  static String trackedJob(String uid, String jobId) =>
      '${tracked(uid)}/${documentId(jobId)}';

  static String documentId(String jobId) =>
      'j${base64Url.encode(utf8.encode(jobId)).replaceAll('=', '')}';
}
