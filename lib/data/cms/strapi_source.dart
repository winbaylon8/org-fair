import 'package:http/http.dart' as http;

import '../../models/fair_event.dart';
import '../event_source.dart';

/// Strapi 5 (headless CMS), REST API.
///
/// Content-Type Builder: collection type "Fair Event"
/// (API ID: fair-event, so the URL uses the plural fair-events).
/// Fields: title (Short text), orgId (Short text), startsAt (Datetime),
/// venue (Short text), description (Long text), cancelled (Boolean).
///
/// Strapi 5 answers:
/// { "data": [ { "id": 2, "documentId": "k7f2a9", "title": "Hour of Code",
///               "orgId": "csc", "startsAt": "2026-11-08T05:00:00.000Z",
///               "venue": "CICT Lab 2", "description": null,
///               "cancelled": false, "publishedAt": "..." } ],
///   "meta": { "pagination": { ... } } }
class StrapiEventSource implements EventSource {
  StrapiEventSource(this.client, {required this.baseUrl, this.token = ''});

  final http.Client client;

  /// Your server, e.g. http://localhost:1337 (no slash at the end).
  final String baseUrl;

  /// Empty when the Public role may read fair-events.
  final String token;

  @override
  String get name => 'Strapi';

  @override
  Future<List<FairEvent>> fetchEvents() async {
    // TODO 2 (Strapi): Build the request.
    //   URL:     $baseUrl/api/fair-events
    //   Query:   sort=startsAt:asc and pagination[pageSize]=100
    //            (use Uri.parse(...).replace(queryParameters: {...}))
    //   Headers: 'Authorization': 'Bearer $token', only when token is not empty
    final uri = Uri.parse(baseUrl);
    final headers = <String, String>{};
    // EXPLAIN E3: Open one of the other two CMS files and compare. Which
    // lines differ, and which are the same? Why is the parsing the part
    // that changes most from one CMS to another?
    // This CMS is not the one this app uses, so TODO 3 below is still
    // open and `json` is not read yet. Kept so CI's `flutter analyze`
    // stays green without deleting the starter's line.
    // ignore: unused_local_variable
    final json = await getJson(client, uri, cms: name, headers: headers);

    // TODO 3 (Strapi): Turn the JSON into a List<FairEvent>.
    //   The list is in json['data']. For each item use documentId as the id.
    //   description can be null and cancelled can be null: use ?? '' and ?? false.
    //   startsAt is a String: DateTime.parse(...)
    return const [];
  }
}
