/// Why someone deletes their account, in the order shown. The server knows them by [wire].
enum DeletionReason {
  metSomeone('met_someone'),
  fewDuosNearby('few_duos_nearby'),
  notMyMatches('not_my_matches'),
  notWorking('not_working'),
  privacySafety('privacy_safety'),
  takingABreak('taking_a_break'),
  other('other');

  const DeletionReason(this.wire);

  final String wire;
}

/// The server refuses longer comments.
const maxDeletionComment = 500;

/// Whether [typed] confirms with the [word] asked for; capitals and spaces around it don't matter.
bool confirmsDeletion(String typed, String word) => typed.trim().toLowerCase() == word.toLowerCase();
