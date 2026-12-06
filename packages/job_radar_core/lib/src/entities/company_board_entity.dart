import '../enums/company_board_provider_enum.dart';

class CompanyBoardEntity {
  final String companyName;
  final CompanyBoardProviderEnum provider;
  final String slug;

  const CompanyBoardEntity({
    required this.companyName,
    required this.provider,
    required this.slug,
  });
}
