/// A small offline quote bank. No network call — picks deterministically
/// based on the day of the year so it changes daily but never fetches.
class QuoteService {
  static const List<String> _quotes = [
    "Small daily progress leads to big results.",
    "Discipline is choosing between what you want now and what you want most.",
    "Focus on being productive instead of busy.",
    "The pain of studying is temporary. Regret is not.",
    "You don't have to be great to start, but you have to start to be great.",
    "One more chapter today is one less tomorrow.",
    "Consistency beats intensity.",
    "Your future self is watching you right now through memories.",
    "Hard days build the results easy days can't.",
    "Every hour counts. Make this one count.",
  ];

  String getTodayQuote() {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return _quotes[dayOfYear % _quotes.length];
  }
}
