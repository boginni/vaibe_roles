import 'package:dio/dio.dart';

import '../dto/entities/company_board_entity.dart';
import 'company_boards_datasource.dart';
import 'default_company_boards.dart';
import 'get_on_board_datasource.dart';
import 'github_vagas_datasource.dart';
import 'hacker_news_datasource.dart';
import 'himalayas_datasource.dart';
import 'job_source_datasource.dart';
import 'jobdata_datasource.dart';
import 'jobicy_datasource.dart';
import 'remotar_datasource.dart';
import 'remote_ok_datasource.dart';
import 'remotive_datasource.dart';
import 'we_work_remotely_datasource.dart';
import 'working_nomads_datasource.dart';

List<JobSourceDatasource> createDefaultJobSources(
  Dio dio, {
  String githubToken = '',
  List<CompanyBoardEntity> companyBoards = defaultCompanyBoards,
}) {
  return [
    RemotiveDatasource(dio),
    RemoteOkDatasource(dio),
    HimalayasDatasource(dio),
    JobicyDatasource(dio),
    JobdataDatasource(dio),
    WorkingNomadsDatasource(dio),
    WeWorkRemotelyDatasource(dio),
    RemotarDatasource(dio),
    GetOnBoardDatasource(dio),
    HackerNewsDatasource(dio),
    GithubVagasDatasource(dio, token: githubToken),
    CompanyBoardsDatasource(dio, boards: companyBoards),
  ];
}
