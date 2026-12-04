import '../../../core/utils/json.dart';

class Author {
  const Author(this.uid, this.username, this.displayName, this.photoUrl);
  final String uid;
  final String username;
  final String displayName;
  final String? photoUrl;
  bool get isDeleted => uid == 'deleted';
  factory Author.fromJson(Object? v) {
    final j = asJson(v);
    return Author('${j['uid']}', '${j['username']}', '${j['displayName']}', asStr(j['photoUrl']));
  }
}

class PublicVehicle {
  const PublicVehicle({required this.make, required this.model, required this.year, required this.engine, required this.fuelType, required this.transmission});
  final String make;
  final String model;
  final int year;
  final String? engine;
  final String fuelType;
  final String transmission;
  String get label => '$make $model · $year';
  factory PublicVehicle.fromJson(Object? v) {
    final j = asJson(v);
    return PublicVehicle(make: '${j['make']}', model: '${j['model']}', year: asInt(j['year']) ?? 0, engine: asStr(j['engine']), fuelType: '${j['fuelType'] ?? 'other'}', transmission: '${j['transmission'] ?? 'other'}');
  }
}

class Post {
  const Post({
    required this.id,
    required this.author,
    required this.vehicle,
    required this.type,
    required this.title,
    required this.body,
    required this.symptomCategory,
    required this.tags,
    required this.conditions,
    required this.mileage,
    required this.serviceAction,
    required this.outcome,
    required this.photos,
    required this.status,
    required this.solution,
    required this.acceptedReplyId,
    required this.replies,
    required this.helpful,
    required this.saves,
    required this.isDemo,
    required this.createdAt,
    required this.lastActivityAt,
    required this.viewerHelpful,
    required this.viewerSaved,
    required this.viewerIsOwner,
    this.maskedPersonalData = const [],
  });

  final String id;
  final Author author;
  final PublicVehicle vehicle;
  final String type;
  final String title;
  final String body;
  final String symptomCategory;
  final List<String> tags;
  final List<String> conditions;
  final int? mileage;
  final String? serviceAction;
  final String? outcome;
  final List<String> photos;
  final String status;
  final String? solution;
  final String? acceptedReplyId;
  final int replies;
  final int helpful;
  final int saves;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime lastActivityAt;
  final bool viewerHelpful;
  final bool viewerSaved;
  final bool viewerIsOwner;
  final List<String> maskedPersonalData;

  bool get isSolved => status == 'solved';

  Post copyWith({bool? viewerHelpful, int? helpful, bool? viewerSaved, int? saves, int? replies, String? status, String? solution}) => Post(
        id: id,
        author: author,
        vehicle: vehicle,
        type: type,
        title: title,
        body: body,
        symptomCategory: symptomCategory,
        tags: tags,
        conditions: conditions,
        mileage: mileage,
        serviceAction: serviceAction,
        outcome: outcome,
        photos: photos,
        status: status ?? this.status,
        solution: solution ?? this.solution,
        acceptedReplyId: acceptedReplyId,
        replies: replies ?? this.replies,
        helpful: helpful ?? this.helpful,
        saves: saves ?? this.saves,
        isDemo: isDemo,
        createdAt: createdAt,
        lastActivityAt: lastActivityAt,
        viewerHelpful: viewerHelpful ?? this.viewerHelpful,
        viewerSaved: viewerSaved ?? this.viewerSaved,
        viewerIsOwner: viewerIsOwner,
      );

  factory Post.fromJson(Json j) {
    final counts = asJson(j['counts']);
    final viewer = asJson(j['viewer']);
    return Post(
      id: '${j['id']}',
      author: Author.fromJson(j['author']),
      vehicle: PublicVehicle.fromJson(j['vehicle']),
      type: '${j['type']}',
      title: '${j['title']}',
      body: '${j['body']}',
      symptomCategory: '${j['symptomCategory']}',
      tags: asStringList(j['tags']),
      conditions: asStringList(j['conditions']),
      mileage: asInt(j['mileage']),
      serviceAction: asStr(j['serviceAction']),
      outcome: asStr(j['outcome']),
      photos: asStringList(j['photos']),
      status: '${j['status']}',
      solution: asStr(j['solution']),
      acceptedReplyId: asStr(j['acceptedReplyId']),
      replies: asInt(counts['replies']) ?? 0,
      helpful: asInt(counts['helpful']) ?? 0,
      saves: asInt(counts['saves']) ?? 0,
      isDemo: j['isDemo'] == true,
      createdAt: asDate(j['createdAt']) ?? DateTime.now(),
      lastActivityAt: asDate(j['lastActivityAt']) ?? DateTime.now(),
      viewerHelpful: viewer['helpful'] == true,
      viewerSaved: viewer['saved'] == true,
      viewerIsOwner: viewer['isOwner'] == true,
      maskedPersonalData: asStringList(j['maskedPersonalData']),
    );
  }
}

class Reply {
  const Reply({required this.id, required this.author, required this.body, required this.helpfulCount, required this.isDemo, required this.createdAt, required this.viewerHelpful, required this.viewerIsOwner});
  final String id;
  final Author author;
  final String body;
  final int helpfulCount;
  final bool isDemo;
  final DateTime createdAt;
  final bool viewerHelpful;
  final bool viewerIsOwner;
  Reply copyWith({bool? viewerHelpful, int? helpfulCount}) => Reply(id: id, author: author, body: body, helpfulCount: helpfulCount ?? this.helpfulCount, isDemo: isDemo, createdAt: createdAt, viewerHelpful: viewerHelpful ?? this.viewerHelpful, viewerIsOwner: viewerIsOwner);
  factory Reply.fromJson(Json j) {
    final viewer = asJson(j['viewer']);
    return Reply(
      id: '${j['id']}',
      author: Author.fromJson(j['author']),
      body: '${j['body']}',
      helpfulCount: asInt(j['helpfulCount']) ?? 0,
      isDemo: j['isDemo'] == true,
      createdAt: asDate(j['createdAt']) ?? DateTime.now(),
      viewerHelpful: viewer['helpful'] == true,
      viewerIsOwner: viewer['isOwner'] == true,
    );
  }
}

class VocabularyItem {
  const VocabularyItem(this.id, this.label, this.category);
  final String id;
  final LocalizedText label;
  final String? category;
}

class Vocabulary {
  const Vocabulary(this.categories, this.tags, this.conditions);
  final List<VocabularyItem> categories;
  final List<VocabularyItem> tags;
  final List<VocabularyItem> conditions;

  String tagLabel(String id, String lang) => tags.where((t) => t.id == id).firstOrNull?.label.of(lang) ?? id;
  String conditionLabel(String id, String lang) => conditions.where((t) => t.id == id).firstOrNull?.label.of(lang) ?? id;
  String categoryLabel(String id, String lang) => categories.where((t) => t.id == id).firstOrNull?.label.of(lang) ?? id;

  factory Vocabulary.fromJson(Json j) => Vocabulary(
        asJsonList(j['categories']).map((c) => VocabularyItem('${c['id']}', LocalizedText.fromJson(c['label']), null)).toList(),
        asJsonList(j['tags']).map((c) => VocabularyItem('${c['id']}', LocalizedText.fromJson(c['label']), asStr(c['category']))).toList(),
        asJsonList(j['conditions']).map((c) => VocabularyItem('${c['id']}', LocalizedText.fromJson(c['label']), null)).toList(),
      );
}

class MatchReason {
  const MatchReason(this.code, {this.deltaKm, this.tags = const [], this.conditions = const [], this.deltaYears});
  final String code;
  final int? deltaKm;
  final List<String> tags;
  final List<String> conditions;
  final int? deltaYears;
  factory MatchReason.fromJson(Json j) => MatchReason('${j['code']}', deltaKm: asInt(j['deltaKm']), tags: asStringList(j['tags']), conditions: asStringList(j['conditions']), deltaYears: asInt(j['deltaYears']));
}

class SimilarResult {
  const SimilarResult({required this.post, required this.score, required this.components, required this.reasons, required this.sharedTags, required this.mileageDeltaKm});
  final Post post;
  final double score;
  final Map<String, double> components;
  final List<MatchReason> reasons;
  final List<String> sharedTags;
  final int? mileageDeltaKm;
  factory SimilarResult.fromJson(Json j) {
    final details = asJson(j['details']);
    return SimilarResult(
      post: Post.fromJson(asJson(j['post'])),
      score: asDouble(j['score']) ?? 0,
      components: asJson(j['components']).map((k, v) => MapEntry(k, asDouble(v) ?? 0)),
      reasons: asJsonList(j['reasons']).map(MatchReason.fromJson).toList(),
      sharedTags: asStringList(details['sharedTags']),
      mileageDeltaKm: asInt(details['mileageDeltaKm']),
    );
  }
}

class SimilarResponse {
  const SimilarResponse(this.results, this.scopesSearched);
  final List<SimilarResult> results;
  final List<String> scopesSearched;
  factory SimilarResponse.fromJson(Json j) => SimilarResponse(asJsonList(j['results']).map(SimilarResult.fromJson).toList(), asStringList(j['scopesSearched']));
}
