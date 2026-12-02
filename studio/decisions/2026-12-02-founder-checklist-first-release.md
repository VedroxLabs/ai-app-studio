# Founder checklist before the first release (shaping-steps, then yarn-runway)

Status 2026-12-02: shaping-steps has QA, Compliance and Uniqueness PASS. Legal is blocked only on the human items below. None of them is urgent: nothing can be published until the Play Console account exists.

## H1. Trademark searches an agent can't run (about 15 minutes in a browser)
WIPO Brand DB and EUIPO TMview block automated clients. USPTO was searched by the agent and is clear.
1. https://branddb.wipo.int: search "shaping steps" and "shaping step", then check classes 9, 28 and 41.
2. https://www.tmdn.org/tmview: run the same searches.
3. Save screenshots to `apps/shaping-steps/research/` (or just reply "nothing found").
4. Confirm that the unrelated, unregistered therapy business "Shaping Steps ABA" (Austin, TX) is acceptable.
Repeat for "Yarn Runway" when that app reaches the legal gate.

## H2. First-release legal sign-off (you or counsel)
1. Read `templates/privacy-policy.md` and `checklists/legal-screen.md` once.
2. Approve or edit the "US states" section in `apps/shaping-steps/store/privacy-policy.md` (marked HUMAN REVIEW REQUIRED). The reviewer should answer:
   - Is a "Do Not Sell or Share" link needed?
   - How are Global Privacy Control signals handled?
   - Does the policy work as a notice at collection?
3. When you create AdMob, publish a "US states regulations" message under Privacy & messaging. The policy's opt-out paragraph depends on it.

## Release preconditions (when you are ready to publish; see gates/compliance.md RP-1 to RP-10)
Play Console ($25, decision #15), AdMob, public policy hosting, support email and developer name, an upload signing key. After that, compliance runs again on the signed bundle.
