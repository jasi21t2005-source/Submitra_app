/// Guideline model for App Store review guidelines.
class Guideline {
  final String code;
  final String title;
  final String summary;
  final List<String> commonCauses;
  final List<String> fixSteps;
  final String replyTemplate;
  final List<String> keywords;
  final String officialUrl;

  const Guideline({
    required this.code,
    required this.title,
    required this.summary,
    required this.commonCauses,
    required this.fixSteps,
    required this.replyTemplate,
    required this.keywords,
    required this.officialUrl,
  });
}