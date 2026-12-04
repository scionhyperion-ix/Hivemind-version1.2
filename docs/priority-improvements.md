# Priority improvements

Implemented locally on 11 September 2026.

## Explicit deletion

Members, front history, journals, subsystems and relationship-group notes now have visible delete buttons with confirmation. Swiping no longer deletes these records. Selection modes hide individual delete buttons. The shared control waits for completion, prevents repeat taps and reports failures. Member and journal related-row removal is transactional.

## Journal organisation

The author picker searches member names and display names. Author selection combines with existing content, system and tag filters. Pinned entries appear first, then newest entries. Member profiles link to their journals, and new entries opened there select the member as author. Schema 25 adds the pin flag, with migration and older-backup normalization preserving existing journals. Journal contents retain encryption.

Folders, folder locks and a separate journal tag taxonomy remain outside this batch.

## Front status labels

Switch Front supports multiple labels and individual member overrides. The label button opens a suggested-label picker and editable semicolon-separated text. Chosen overrides appear below the member name before saving. Clearing the field explicitly clears that member's status. Members already fronting retain their session ID, start time and other details; status changes are recorded in the existing change history. Editing past and ongoing sessions also accepts multiple labels.

Duplicate labels are removed without regard to letter case. Up to 20 labels of 100 characters each are accepted. Existing single-label statuses remain readable.

## Scheduled encrypted backups

Settings > Backup and Restore > Scheduled backups provides daily or weekly scheduling on Android. Enabling a schedule requires a password of at least 12 characters with confirmation. The password stays in secure device storage; schedules and passwords are device-local and excluded from portable preferences. No schedule is enabled automatically.

The worker validates and encrypts a complete snapshot, writes it atomically, retains seven completed copies and removes interrupted staging files. Backup work coordinates with restore/wipe operations and refuses to copy an unfinished recovery state. Wiping clears the schedule, stored password and scheduled copies. The page shows the latest success or failure, provides Back up now and allows copies to be exported.

These copies stay in app storage. Export elsewhere to protect against device loss or uninstalling the app. Android decides when background work runs; daily and weekly intervals are not exact appointments. The implementation uses [Flutter Workmanager](https://github.com/fluttercommunity/flutter_workmanager/blob/main/docs/quickstart.mdx). Actual execution while the app is closed has not been verified on a physical Android device in this pass.

## Validation

Coverage includes old database and backup migrations, journal filtering/pinning and deletion confirmation, preserved front timers with per-member labels, narrow-screen status editing with enlarged text, encrypted scheduled copies, retention, interrupted files, pending recovery and wipe cleanup. All 124 tests passed. App-wide analysis reported no errors or warnings, with informational style and deprecation notices remaining. The final Android debug APK built successfully.
