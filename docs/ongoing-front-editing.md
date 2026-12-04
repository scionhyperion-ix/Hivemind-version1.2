# Ongoing front editing

Use the pencil button on a current front in the Dashboard or Fronting page. Edit the member, start date and time, main-fronter marker, status, notes, mood, or energy, then select Save changes. Cancel discards the changes. The existing session ID stays the same and its timer continues unless the start time is deliberately corrected.

Choosing another member corrects attribution for the whole session. It is not a new switch. Making a session the main front clears the marker from other ongoing sessions in the same system without restarting their timers. The main-fronter marker and the optional free-text status are separate controls. Turning off the marker can leave no main fronter.

Switch Front initially selects the current members. Retained members keep their session IDs, start times, status, notes, mood, and energy. Deselected members end at save time; newly selected members begin at save time. The selected main marker can change without restarting sessions. The status, notes, mood, and energy in the switch form apply only to newly starting members. Deselecting everyone requires a confirmation before ending all current fronts.

Member correction and backdating reject overlaps with another session for the same member. Different members may overlap normally. Future start times are rejected. Archived members can remain in their existing sessions, but cannot be selected as a new replacement or new fronter. Ended or changed sessions cannot be overwritten from an old editor: close and reopen to review the current data. Switch Front also rejects a stale selection snapshot. Writes are transactional and blocked during data maintenance.

These edits replace current session details. They do not create a timestamped log of each status, mood, or energy change. Full history browsing, a visual timeline, repeated mood observations, and choosing a backdated initial time directly in Switch Front remain separate survey requests.

Regression coverage includes preserved IDs and timers, member correction, moving the main marker, join/leave changes, empty selections, overlap boundaries, future dates, stale or ended sessions, invalid members, transaction rollback, maintenance, archived members, form cancellation, conflict messages, and enlarged text with the keyboard open.

The full automated suite passes 52 tests. The new fronting coverage includes nine service tests and seven interaction/layout tests. Analysis reports no errors or warnings in the edited code and tests; existing informational style notices remain. Physical-device interaction and notification behavior still need a device check.
