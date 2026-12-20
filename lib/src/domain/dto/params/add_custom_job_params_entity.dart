import '../enums/custom_job_status_enum.dart';

class AddCustomJobParamsEntity {
  const AddCustomJobParamsEntity({
    required this.title,
    required this.company,
    required this.status,
    required this.date,
    this.url = '',
    this.location = '',
  });

  final String title;
  final String company;
  final String url;
  final String location;
  final CustomJobStatusEnum status;
  final DateTime date;

  String get normalizedUrl {
    final trimmedUrl = url.trim();
    final hasScheme = trimmedUrl.startsWith(RegExp('https?://'));

    if (trimmedUrl.isEmpty || hasScheme) {
      return trimmedUrl;
    }

    return 'https://$trimmedUrl';
  }
}
