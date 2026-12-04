# Privacy and data reliability

This implementation covers the app lock, historical chat migration, complete encrypted backups, restoration, local deletion, and repeatable imports.

## App lock

The lock covers the full navigator, including open dialogs and nested screens. Private content stays hidden until startup and resume checks finish. Storage errors keep the app closed behind a retry screen. The app also covers its content while inactive.

Forgotten PIN help does not disable the lock. Changing or removing an existing PIN requires the current PIN. PIN credentials are stored as one secure-storage record using a random salt and PBKDF2-HMAC-SHA256. Existing SHA-256 credentials migrate after a successful check. Five failed attempts introduce a persisted delay, increasing up to fifteen minutes. PIN entry remains scrollable on small screens and with larger text.

The app PIN is an application access control. It does not encrypt the entire SQLite database. Journals remain encrypted at rest. Existing device-level protections still matter.

## Database upgrades

Schema version 23 checks which tables and columns actually exist before adding missing structures. Migration failures roll back instead of being swallowed. Older chat messages with missing or invalid rooms are assigned to their system's General room without changing their content, author, or timestamp. Already deleted messages cannot be reconstructed.

Internal import history is kept separately from user-facing records. A fresh primary system and General room are recreated after deletion.

## Encrypted backup format

New exports use the `.hivemind` extension. AES-256-GCM authenticates the complete backup with a password-derived key. Each export has a random salt and nonce. Passwords require at least twelve characters and are not saved by the app.

Backups include all seventeen user-data tables, their fields and timestamps, external import identity history, supported profile and accessibility preferences, page names, fronting preferences, and app-managed local images. Remote image URLs are preserved; remote image files are not downloaded into the backup. Normal backups do not include PIN credentials or device encryption keys. The damaged-data recovery archive described below includes the journal key inside its password-encrypted payload.

Journal content is decrypted in memory before the complete backup is encrypted. On restoration it is encrypted again with the destination device's journal key. A journal that cannot be decrypted stops export or legacy conversion instead of producing a silently unusable backup.

Backups are limited to 128 MB, with at most 48 MB of local image bytes, 20 MB per image, and 2,000 image files. Invalid attachment paths, missing local image references, unsupported schema versions, invalid fields, broken links, duplicate primary keys, and cyclic subsystem hierarchies are rejected before replacement.

Android automatic cloud backup and device transfer of app storage are excluded. Use an encrypted export for recovery and device changes. This prevents a device-bound journal key and its encrypted records from being transferred independently. Android's backup controls are documented at [Android Developers](https://developer.android.com/identity/data/autobackup).

## Restore behavior

Restore replaces the current local dataset. It does not merge it. The review dialog shows record counts and explains replacement before proceeding.

The app first saves an encrypted safety copy under its `hivemind_backups` directory. The safety copy uses the password entered for restoration. If current data fails normal backup validation, the app instead writes a password-encrypted damaged-data recovery archive. It retains original table rows, preferences, available app-managed images, original image paths, and the current journal key. SQLite blobs, including unreadable journals, are preserved as objects with a `blob_base64` field. The payload is identified by `archive_type: damaged_data_recovery_v1`; `asset_paths` maps original paths to entries in `assets` and `journal_key_base64` holds the current key. The reason normal capture failed is retained too.

This archive is for manual recovery and is deliberately rejected by normal restore. It does not repair damaged ciphertext or recreate missing images. The restore review and completion screens explain this limitation. Normal exports remain strict. If either kind of safety copy cannot be written, replacement does not start, and a failure before replacement does not lock unchanged data behind recovery.

Backup file reads enforce the input limit as bytes arrive. Gzip input is fed to the decoder in chunks of at most 1 KB, with a synchronous output sink that stops on the expanded limit and cancels the source. Accepted contents are still assembled in memory for JSON parsing and cryptographic processing; the size limit is not a guarantee of total process memory usage.

The maintenance cover excludes focus and pointer input from hidden screens while work, recovery, or a completion notice is active.

Database replacement is transactional. Images use verified content-based names and repeated restores reuse the same files. Newly written images are removed if replacement fails. Profile and image references are rewritten for the destination device.

A database marker records pending preference changes. If the process stops after the database commit, startup completes those changes before opening the app. The app rebuilds its screens after restoration so old screen state is not retained. The current app PIN remains unchanged.

Version 1 JSON and gzip backups are accepted with an explicit incomplete-backup notice. They cannot recover chats, relationships, templates, preferences, or other information the older exporter never saved. Their journals require a usable original or legacy journal key. A new password is requested to protect the safety copy before a legacy restore.

## Local deletion

Deletion requires confirmation by typing DELETE and the current PIN when a lock is enabled. It removes user tables, import history, app-managed image files, cached network images, temporary crop files, supported app preferences, PIN credentials, and internal safety copies. The journal key is rotated after records are deleted.

An interrupted deletion is marked in the database and completed on restart before normal screens open. Unrelated files and exported backups outside the internal safety-copy directory remain. The database uses secure deletion, a WAL checkpoint, and compaction; this is not a promise of physical erasure from flash storage or removal of copies held elsewhere.

Legacy avatars and banners in shared Documents folders are deleted only when referenced by app records or profile preferences. An unreferenced old file in those shared folders is preserved because its ownership cannot be established safely. Markdown images use the app's dedicated folder and generated hash names. Symbolic links are rejected. New restored images use verified hash-based names under `hivemind_restored_assets`.

## External imports

PluralKit, Tupperbox, and Simply Plural imports use source record IDs where available. Re-importing recognized records preserves local edits. Distinct source IDs sharing a name remain separate. Exports without IDs use a content fingerprint, so identical records without IDs cannot be distinguished.

An untracked existing record is adopted only when there is a unique matching record without existing import history. Previously imported records that were renamed before this implementation may not be recognizable because older versions did not store their source IDs.

API data is fetched before mutations. Each database import runs in a transaction, including its import history. Simply Plural members retain membership in multiple imported groups. This does not expand the external importers into full mirrors of those services.

## Verification

The regression suite uses temporary databases, temporary folders, mock secure storage, mock preferences, and mock HTTP responses. It covers historical upgrades, every user table and field, different journal keys, wrong passwords, modified ciphertext, invalid backups, image portability, repeated imports and restores, transaction failures, interrupted recovery, complete local deletion, and lock behavior on startup, resume, nested routes, and small screens.

An Android debug build verifies compilation and packaging. A physical-device check of secure storage, the document picker, notification cancellation, and an actual installed-version upgrade is still needed before release distribution.

Direct relationships are included in schema 22 backups with their endpoints, direction, label, and notes. Schema 21 encrypted backups are upgraded during validation by adding an empty direct-relationship table. Deleting a member removes direct relationships involving that member.

Schema 23 adds front-change snapshots with saved timestamps and previous/new status, mood and energy values. Inserts and relevant updates record snapshots atomically; unchanged values add no event. Deleting a session removes its log. Backup restoration suppresses generated snapshots inside its transaction, so stored history is restored exactly once. Schema 21 and 22 backups upgrade with an empty history table instead of fabricated past events.
