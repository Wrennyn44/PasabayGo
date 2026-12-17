/// Customer rating and review submitted after a completed request.
class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.requestId,
    required this.riderName,
    required this.serviceName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.reportedIssue,
  });

  final String id;
  final String requestId;
  final String riderName;
  final String serviceName;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final String? reportedIssue;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request_id': requestId,
      'rider_name': riderName,
      'service_name': serviceName,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
      'reported_issue': reportedIssue,
    };
  }
}
