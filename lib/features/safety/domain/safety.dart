/// Why someone is reporting (DD-UXD-001 D12). [wire] is the value `public.report()` accepts.
enum ReportReason {
  underage('underage'),
  fakeProfile('fake_profile'),
  harassment('harassment'),
  inappropriate('inappropriate'),
  safety('safety'),
  other('other');

  const ReportReason(this.wire);
  final String wire;
}

/// What is being reported. The D12 sheet's title and block toggle follow from it.
sealed class ReportTarget {
  const ReportTarget();

  /// `public.report()`'s `p_target_type`.
  String get type;

  /// `public.report()`'s `p_target_id`.
  String get id;
}

/// A whole duo, from its Discover card or the chat header. Blocking blocks both people.
final class DuoReport extends ReportTarget {
  const DuoReport({required this.duoId, required this.name});

  final String duoId;

  /// How the duo is shown: its name, or the two first names.
  final String name;

  @override
  String get type => 'duo';

  @override
  String get id => duoId;
}

/// One chat message, from a long press. Blocking blocks the person who sent it.
final class MessageReport extends ReportTarget {
  const MessageReport({required this.messageId, required this.senderName, required this.body});

  final int messageId;
  final String senderName;
  final String body;

  @override
  String get type => 'message';

  @override
  String get id => '$messageId';
}
