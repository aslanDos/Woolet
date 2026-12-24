/// Deletion would leave an existing record without a required reference.
class RecordInUse implements Exception {
  const RecordInUse({this.byBudget = false});
  final bool byBudget;
}
