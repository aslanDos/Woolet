/// Deletion would leave an existing transaction without a required reference.
class RecordInUse implements Exception {
  const RecordInUse();
}
