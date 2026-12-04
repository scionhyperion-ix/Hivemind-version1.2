import '../database/database.dart';

class MemberSearchService {
  final AppDatabase db;
  MemberSearchService(this.db);

  Future<List<Alter>> filter(
    List<Alter> members, {
    required String query,
    Set<int> tagIds = const {},
    bool includePrivate = false,
  }) async {
    final text = query.trim().toLowerCase();
    final fields = text.isEmpty
        ? <CustomField>[]
        : await db.select(db.customFields).get();
    final fieldMatches = fields
        .where(
          (f) =>
              f.alterId != 0 &&
              (includePrivate || !f.isPrivate) &&
              (f.fieldValue?.toLowerCase().contains(text) ?? false),
        )
        .map((f) => f.alterId)
        .toSet();
    final assignments = tagIds.isEmpty
        ? <AlterTag>[]
        : await db.select(db.alterTags).get();
    final tagsByMember = <int, Set<int>>{};
    for (final assignment in assignments) {
      tagsByMember
          .putIfAbsent(assignment.alterId, () => {})
          .add(assignment.tagId);
    }
    return members
        .where(
          (a) =>
              tagIds.every(
                (id) => tagsByMember[a.alterId]?.contains(id) ?? false,
              ) &&
              (text.isEmpty ||
                  a.name.toLowerCase().contains(text) ||
                  (a.displayName?.toLowerCase().contains(text) ?? false) ||
                  fieldMatches.contains(a.alterId)),
        )
        .toList();
  }
}
