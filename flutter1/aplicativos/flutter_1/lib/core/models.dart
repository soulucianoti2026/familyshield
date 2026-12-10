class TrustedContact {
  const TrustedContact({
    required this.name,
    required this.relationship,
    required this.phone,
  });
  final String name, relationship, phone;
  Map<String, dynamic> toJson() => {
    'name': name,
    'relationship': relationship,
    'phone': phone,
  };
  factory TrustedContact.fromJson(Map<String, dynamic> json) => TrustedContact(
    name: json['name'] as String,
    relationship: json['relationship'] as String,
    phone: json['phone'] as String,
  );
}

class MessageAnalysis {
  const MessageAnalysis({
    required this.id,
    required this.message,
    required this.category,
    required this.score,
    required this.signals,
    required this.createdAt,
    this.source = 'manual',
    this.answers = const {},
    this.outcome,
  });
  final String id, message, category, source;
  final int score;
  final List<String> signals;
  final DateTime createdAt;
  final Map<String, bool> answers;
  final String? outcome;
  String get level => score >= 70
      ? 'ALTO RISCO'
      : score >= 40
      ? 'ATENÇÃO'
      : 'CONTEXTO LIMITADO';
  MessageAnalysis verified(
    Map<String, bool> answers,
    String outcome,
    int score,
  ) => MessageAnalysis(
    id: id,
    message: message,
    category: category,
    score: score,
    signals: signals,
    createdAt: createdAt,
    source: source,
    answers: Map.unmodifiable(answers),
    outcome: outcome,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'message': message,
    'category': category,
    'score': score,
    'signals': signals,
    'createdAt': createdAt.toIso8601String(),
    'source': source,
    'answers': answers,
    'outcome': outcome,
  };
  factory MessageAnalysis.fromJson(Map<String, dynamic> j) => MessageAnalysis(
    id: j['id'] as String,
    message: j['message'] as String,
    category: j['category'] as String,
    score: j['score'] as int,
    signals: List<String>.from(j['signals'] as List),
    createdAt: DateTime.parse(j['createdAt'] as String),
    source: j['source'] as String,
    answers: Map<String, bool>.from(j['answers'] as Map? ?? {}),
    outcome: j['outcome'] as String?,
  );
}
