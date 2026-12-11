# Handoff 04: flutter-builder → compliance-gate

- **App:** `mix-ledger` · **Stage:** build → permission pre-approval (request) · **Date:** 2026-12-05

## Delivered
- apps/mix-ledger/app/lib/features/reminders/reminders.dart: dump-reminder logic (ask once, schedule mixed date + shelf life at 09:00 local, inexact; cancel on dump/delete) behind a `ReminderScheduler` interface, tested with a fake (test/reminders_test.dart).
- apps/mix-ledger/app/lib/app/app_config.dart: `dumpRemindersEnabled = false`. Production passes no scheduler, so the editor hides the reminder switch.

## Definition of done (met?)
- [x] No permission beyond `INTERNET` / `ACCESS_NETWORK_STATE` is in the app manifest (builder rule: any other permission needs a compliance pre-approval file, and none exists).
- [ ] Spec AC9 "reminders" works on device: blocked on this request.

## Open issues / risks
- spec.md "Data" lists `POST_NOTIFICATIONS` (asked only when the user turns a reminder on, with the in-context help line "One notification at 9:00 on the day the shelf life ends.") and `RECEIVE_BOOT_COMPLETED` (re-schedule after reboot). No exact-alarm permission. No data leaves the device.
- Enabling also adds two pub.dev packages: `flutter_local_notifications` (BSD-3-Clause) and `timezone` (BSD-2-Clause). The plugin brings its own scheduled/boot receivers into the merged manifest.

## Asks of the receiver
1. Pre-approve (or refuse) `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` for mix-ledger in a file under `apps/mix-ledger/gates/`.
2. If approved, flutter-builder adds the two permissions, the plugin-backed `ReminderScheduler`, flips `dumpRemindersEnabled`, and passes the scheduler in `main.dart`. The guard test in `test/reminders_test.dart` keeps the flag and the manifest in step.
3. If refused, product-spec drops the reminder from the spec (AC9 first half).
