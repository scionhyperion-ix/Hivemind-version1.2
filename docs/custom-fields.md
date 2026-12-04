# Custom-field improvements

Implemented on 11 September 2026.

Member templates now save field values, privacy, types and order. Choosing a template in Add Member applies these fields when saving. Older templates that contain only field definitions remain usable. Existing global definitions are added as unused placeholders only when the template does not already contain that name. Member creation, fields and tag assignments save in one transaction.

Settings > Custom Fields > Reorder fields provides up/down controls. This controls Settings and the Add Field picker. Profiles keep their own order. Global edits preserve existing values and privacy flags, duplicate global names are rejected, and creating fields is transactional.

Profile fields now have explicit edit and remove buttons. Removal requires confirmation, affects only that member, and leaves the global definition intact. Editing retains the details tab scroll controller and content while the data refreshes. Reordering uses positive positions so an empty first field remains visible. Adding a field appends after the highest existing position.

Profile checks also fixed a relationship prompt overflow and made Front History available on mobile profiles as well as desktop profiles.

No database schema change is required. Existing backup storage includes the custom fields and template JSON.

Verification: all 92 tests passed, including template application through Add Member, privacy preservation, global ordering on a narrow screen with enlarged text, confirmed profile removal, scroll retention after editing, and empty-field visibility after reordering. The Android debug build succeeded.

Follow-up review: date editing now reads the stored day/month/year format as well as ISO dates and opens on the saved date. Profile and global removal validate the selected field before deleting, reject stale selections, and report failures without silently removing newer data. Tests cover these cases and verify profile removal leaves other members and the global definition intact.
