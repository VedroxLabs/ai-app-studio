---
name: kill-review
description: Apply the pre-written kill criteria to live apps mechanically (handbook §6.3). Use weekly once apps are live.
---

# Kill review

For each app whose registry status is `live`:
1. Read `apps/<slug>/metrics.md`.
2. If **installs ≥ 1,000 and D7 retention < 10%**: kill it.
3. If **90 or more days since launch and revenue < $50 in the last 30 days**: kill it.
4. If there is a **policy flag** from Play: stop all releases for the app and run
   `compliance-gate` now. If the flag threatens the account (strike, suspension warning), it is a
   Founder escalation (`/escalate`).
5. Killing means delegating to `growth-publisher` to unpublish (once accounts exist), setting
   the registry status to `killed`, adding one line of reason to `studio/decisions/log.md`, and
   keeping the app folder. Never delete it, because the registry prevents remakes.

There is no debate. Killing is execution, not a decision (handbook §5.3).
