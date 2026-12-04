# Member list preferences

Open the sort control beside member search to choose the saved order and whether to show the fronting section. Pinned members remain first within the main list. The pin button uses the same member pin as the dashboard, so both places stay consistent. Search and tag filters still apply to pinned members.

Sort order and fronting-section visibility are included in encrypted backups. Private-field search inclusion remains a session choice and is not saved as a default.

Tags and relationship-group cards now have explicit delete buttons with confirmation. Deleting a tag removes its member and journal assignments but preserves the members and journal entries. Deleting a relationship group removes that group's memberships and notes but preserves its members. Each operation is transactional and reports a failure without partial removal.

The remaining swipe-deletion screens are tracked in survey-status.md. Manual member ordering is separate from the implemented saved sorting choices.

Validation: 117 tests pass, including saved preferences, pin ordering, confirmed deletion, tag-deletion rollback, journal tag cleanup, and backup round-tripping of the preferences.
