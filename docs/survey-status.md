# Survey implementation status

Reviewed on 11 September 2026 against the current local source, including the privacy and reliability changes, the small dashboard refresh, ongoing-front editing, past sessions, the daily timeline, and direct relationships.

Source: `App Feature Suggestions (Responses).xlsx`, sheet `Form Responses 1`, cells B2:B57. There are 56 non-empty responses. Cell references below identify the original requests. Respondent identifiers and timestamps are omitted.

Present means the relevant capability exists in source. It does not mean every device workflow has been tested. Partial means some support exists but the request is not fully satisfied. Missing means no implementation was found in the relevant screens, services, or data model. These responses are feedback, not instructions to implement every idea.

## Highest-priority remaining work

Ongoing-front editing is now implemented: status, main fronter, start time, notes, member correction, mood, and energy. Adding or removing other fronters preserves uninterrupted sessions. Timestamped status, mood and energy changes are now stored with previous and new values.

1. Front history now supports older entries, date/member filters, full past-session editing, manual insertion, and a daily visual timeline with simultaneous fronts. Member profiles now link to ongoing and completed sessions and their timestamped change logs. Simply Plural work is deferred at the user’s request.
2. Direct two-member relationships now support one-way and mutual labels, notes, editing, confirmed deletion, searchable member selection, and member-filtered access from profiles. Existing groups remain available and profile group links open the selected group. A searchable visual map of direct connections now supports arrows, labels, zoom, member focus, archived-member filtering, and editing.
3. Custom fields now retain template contents, privacy and ordering; global definitions can be reordered in Settings, profile fields have explicit confirmed removal, and editing preserves scroll position. Global order controls Settings and Add Field, while profiles retain individual order.
4. Completed: chat dates and current-fronter priority in the searchable author picker.
5. Completed in the latest batch: explicit confirmed deletion throughout the remaining swipe-delete screens, searchable journal authors, journal pinning and profile access, multiple per-member front statuses, and opt-in Android scheduled encrypted backups. See `priority-improvements.md` for behavior and limits.

These are recommendations based on repeated requests and the current gaps, not commitments to implement all of them in the current phase.

## Request coverage

| Area | Status | What exists and what remains | Survey cells |
| --- | --- | --- | --- |
| Status without a member fronting | Present | Dashboard and Fronting show an editable system-wide status that can be saved or cleared with no active member. It persists independently of front sessions and is included in backups. | B2, B5, B9, B24, B30 |
| Change an ongoing front without resetting its time | Partial | The current editor updates status, main marker, notes, mood, energy, start time, and member without restarting the session. Retained fronters keep their details when others join or leave. Timestamped status, mood and energy change logs are implemented. | B3, B18, B22, B30, B31, B53, B55 |
| Per-person and multiple statuses | Present | Switch Front supports multiple labels and individual member overrides. Retained sessions keep their timers and unchanged details. Blank overrides clear labels explicitly. | B5, B9, B30, B38 |
| Historical front editing and timeline | Present | Completed entries have validated date/time editing, date/member filters, and older entries loaded in batches without a fixed total cap. Manual insertion and a daily visual timeline are now implemented. Past-session editing includes member, times, status, notes, main marker, mood and energy. Member profiles now provide a session list including ongoing fronts, editing and change logs. | B4, B13, B14, B24, B31, B35, B43, B47, B48, B51 |
| Set or correct an active front start time | Present | Active start times can be corrected with date and time pickers. Switch Front also accepts a start time for newly added members, preserving retained sessions and ending removed members at save time. Future starts and same-member overlaps are rejected transactionally. | B24, B53, B55 |
| Front notes and status history | Present | Both are stored. History cards expose dates, status, notes, main-fronter markers, mood and energy. Timestamped status, mood and energy history is now available through Session changes. | B53, B55 |
| Repeated mood logs and custom metrics | Partial | Mood and energy exist, including editing current values. Changes to mood and energy are timestamped. Repeated identical observations, a custom third metric, and a system-wide tracking mode remain. | B26, B38, B55 |
| Status-based analytics and archived-member controls | Partial | Fronting and mood analytics exist. Status comparisons and a consistent archived-member toggle remain. The Stats page already excludes archived members from its member list. | B38 |
| Direct relationships and relationship map | Present | Direct member-to-member relationships support mutual/one-way direction, labels and notes alongside groups. Their visual map supports search, zoom, member focus, archived-member filtering and editing. | B11, B18, B25, B30, B31, B33, B40, B42, B47, B51 |
| Search members when adding a relationship | Present | Group and direct-relationship member pickers have search fields. | B8, B36 |
| Open the specific relationship from a profile | Present | Each profile relationship card opens its selected group. | B52 |
| Member folders and nested tags | Missing | Tags and subsystems exist, but ordinary nested folders, folder icons, parent tags, tag default assignment, and manual tag ordering remain. | B18, B20, B21, B25, B32, B34, B36, B42, B50 |
| Find members by tag and see tag counts | Present | The Tags screen searches tags, lists members, and shows counts. The member list filters by all selected tags, combined with text search. | B8, B12, B18 |
| Member ordering, pinning, and fronting visibility | Partial | Member sorting and the fronting-section visibility setting are saved and included in backups. Pin buttons move members to the top of the list and retain dashboard pinning. Manual custom ordering remains. | B18, B21, B27, B55 |
| Advanced search in custom-field values | Present | Member search matches names, display names and custom-field values. Private fields are excluded unless explicitly included in Filter members. Global placeholders are excluded. | B33 |
| Custom-field ordering and deletion | Present | Profile fields can be reordered and removed with explicit controls. Global definition ordering and explicit confirmed per-profile removal are implemented. New fields append after the highest profile order, and blank fields stay visible after reordering. | B11, B18, B25, B55 |
| Templates containing custom-field content | Present | Member templates retain field names, values, types, privacy flags and order, and applying them to new members restores those fields. Text templates exist separately. | B11, B21, B30 |
| Custom-field links, dates, and editing position | Partial | URL-type fields can open links. General rich-text links need further coverage; day/month-only dates remain. Profile scroll position after editing is now preserved and covered by a widget test. | B11, B25, B30 |
| Member editing convenience | Partial | The archived list provides unarchive and delete controls. Direct archived-member editing, deletion from the edit form, and a larger new-member description editor remain to implement or verify. | B25 |
| Remove accidental swipe deletion | Present | Profile fields, tags, relationship groups, members, front history, journals, subsystems and group notes use explicit confirmed removal. | B28 |
| Journal organisation | Partial | Journals support searchable author selection, pinned-first ordering, system/tag filtering and member-profile access. New entries opened from a member journal select that author. Folders, nested folders, folder locks and separate journal tag taxonomy remain. | B16, B23, B30, B38, B42 |
| Journal and chat images | Partial | Journal markdown supports images. Chat displays plain message text and lacks image attachments. | B16 |
| Inner chat dates and author selection | Implemented | Each message shows its local date, year and time. Current fronters appear first in the searchable author picker, refreshed whenever it opens. Individual message deletion requires confirmation, incoming messages preserve history-reading position, and the composer avoids duplicate keyboard padding. | B15, B27, B47 |
| Inner chat organisation and social features | Partial | Multiple chat rooms exist. Room reordering, nested categories, forums, dedicated private DMs, and polls remain. | B5, B7, B38, B42, B51 |
| Notes, tasks, and mentions | Missing | Dedicated dashboard notes, per-member private notepads/message boards, front-triggered message alerts, to-do lists, and member/group mentions remain. Existing descriptions, journals, and relationship notes cover different uses. | B5, B30, B39, B51 |
| Member galleries, flags, and animated images | Partial | Avatars, banners, and markdown images exist. Dedicated profile galleries and flag badges remain. Image cropping saves JPEG, so animated GIF preservation is not established. | B5, B6, B8, B32 |
| Nested member profiles, multiple systems, and headspace | Partial | Nested subsystems and a system tree exist. Members inside members/facets, multiple independently selectable systems, location profiles, and explicit fusion tracking remain. | B5, B11, B17, B39, B42, B51 |
| Markdown expansion | Partial | The renderer supports tables and images; relationship descriptions use it. Subsystem descriptions/profile text still render as plain text. Rich formatting inside table cells and Ampersand-like colour, size, positioning, and effects need further implementation or verification. | B5, B18, B39 |
| Theme and terminology customisation | Partial | Light/dark modes, accent selection, accessibility options, system/subsystem colours, and page-name changes exist. Full terminology replacement, saved custom palettes, accent averaging from current fronters, and a 12-hour clock preference remain. | B5, B10, B18, B31 |
| Persistent fronting notifications | Present | A fronting notification service and setting exist. Actual Android persistence and cancellation still need device checks. Home-screen widgets are absent. | B5, B19, B20, B36, B45, B57 |
| Cross-device backup completeness | Present in the new implementation | New encrypted backups include records, relationships, banners and other managed images, and preferences. Cross-device file-picker and restore checks on actual devices remain. This is manual transfer, not sync. | B48 |
| Keep chat history through updates | Reliability fix implemented | Migration repair and regression coverage were added. An upgrade from a real installed release still needs testing. Already deleted messages cannot be reconstructed. | B27 |
| Avoid duplicated imports | Reliability fix implemented | Source identity tracking makes recognised repeated imports idempotent and preserves local edits. Older records without IDs can remain ambiguous. Importing another person's file is not a separate friends feature. | B41, B56 |
| Simply Plural import completeness | Partial | The importer handles members, groups as subsystems, and custom-field definitions. Filled-in custom-field values are not copied yet. Front history and full-fidelity coverage also remain. Choosing tags instead of subsystems for groups is absent. | B48, B49, B54 |
| Other integrations and portable exports | Partial | PluralKit and Tupperbox imports and a custom Discord-bot export exist. Ampersand and Octocon importers, SP-compatible export, PK/Tupper-compatible export, and live PK integration remain. | B12, B39, B43, B46, B48 |
| Online features, friends, and scheduled backups | Partial | Opt-in daily/weekly encrypted local backups are implemented for Android, retaining seven copies with manual export. Sync, friend access/sharing and external-folder sync workflows remain. | B4, B12, B29, B37 |
| Ongoing feedback channel | Product decision | One response asks that feedback remain open after the form closes. This is a feedback-process decision, not a missing app feature. | B44 |

## Source evidence

The audit inspected the fronting, analytics, stats, member, profile, archived-member, tag, journal, chat, relationship, subsystem, settings, template, and markdown code, together with the database, image, import, export, backup, notification, and accessibility services. The main locations are `lib/views/`, `lib/widgets/`, `lib/services/`, and `lib/database/database.dart`.

This is a source audit, not a claim that every existing feature has passed a hands-on acceptance test. Rows explicitly marked for verification should stay open until checked in the running app.

## Small dashboard refresh

The visual pass retains the existing accent preference, dark surfaces, rounded cards, member avatars, navigation, and personal system heading. It gives Switch Front more emphasis, improves section-title legibility, stacks quick actions when space or enlarged text requires it, and limits dashboard content width on desktop. This visual pass is separate from the subsequent ongoing-front editing implementation.
