# Front history and direct relationships

Implemented on 10 September 2026.

## Front history

The fronting page loads older completed sessions in batches and filters by member and overlapping date range. Add past front opens the existing editor with start and end times. Existing sessions have an Edit session button for correcting the member, times, status, notes, main marker, mood and energy.

Past sessions can belong to archived members. New or changed times cannot overlap another session for the same member, including an ongoing front. Adjacent sessions are allowed, as are simultaneous fronts for different members. The end must follow the start and cannot be in the future. Stale edits fail without replacing newer changes. Past main-fronter markers do not change current fronts.

Timeline opens a daily view with separate bars for overlapping sessions, including ongoing fronts. Day navigation and a date picker allow browsing previous days. Bars are clipped to the selected local day and use the actual elapsed duration of that day. Active bars refresh each minute. Tapping a bar opens its session editor. Member colours are used unless high-contrast mode is enabled.

## Direct relationships

Open Relationships, then Direct relationships, or use Direct relationships on a member profile. Profile access filters to incoming and outgoing connections for that member.

Add a relationship by selecting two members through searchable pickers, entering a custom label, choosing mutual or one-way direction, and optionally adding notes. Swap direction exchanges the endpoints. Existing groups remain separate and unchanged.

Relationships can be edited or deleted with confirmation. Duplicate mutual relationships are recognized in either endpoint order. One-way connections retain direction. Invalid members, self-links, empty labels and stale edits are rejected. Deleting a member cleans up connections involving them.

## Data and checks

Schema 22 adds the direct-relationship table. Existing schema 21 backups remain readable and new backups include direct relationships. Migration, backup restoration, relationship validation, stale updates, member deletion, past sessions, and narrow-screen UI flows have automated coverage.

Screen tests cover creation of a past session, one-way relationship creation, a narrow timeline with enlarged text, short landscape windows, and immediate relationship-list refresh after deleting a member. Sample-data previews cover light and dark themes. Android device interaction still needs a real device check.

Timestamped status, mood and energy changes and per-profile session lists are now implemented. A relationship graph remains a separate survey feature. Simply Plural work is deferred.

## Follow-up review

The review found and fixed two UI issues: the timeline header could overflow a short landscape window with enlarged text, and direct relationships removed by member deletion could remain visible until the page was reopened. The timeline now uses one scrolling layout, and the relationship stream observes member-table changes as well as relationship changes. Regression tests cover both cases.

## Session changes and member history

Member profiles now open a session list with ongoing fronts first, completed sessions, older entries loaded in batches, edit controls, and per-session change history. Add past front preselects that profile’s member. Session changes is also available from the front editor.

Each change preserves previous and new status, mood and energy values. Timestamps identify when values were saved, including retrospective corrections. Existing sessions have no invented initial log; their first update captures the previous values. No-op saves, note edits, time corrections and main-marker-only edits do not add metric changes. Repeated identical observations are not recorded as new events.
