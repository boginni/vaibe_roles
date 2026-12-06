import 'dart:convert';
import 'dart:io';

String readFixture(String name) {
  return File('test/fixtures/job_sources/$name').readAsStringSync();
}

dynamic readJsonFixture(String name) {
  return jsonDecode(readFixture(name));
}
