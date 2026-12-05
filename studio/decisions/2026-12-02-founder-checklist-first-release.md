# Founder checklist before the first release (shaping-steps, then yarn-runway, then float-rule, then round-repeat, then hook-across)

Status 2026-12-02: shaping-steps has QA, Compliance and Uniqueness PASS. Legal is blocked only on the human items below. None of them is urgent: nothing can be published until the Play Console account exists.

## H1. Trademark searches an agent can't run (about 15 minutes in a browser)
WIPO Brand DB and EUIPO TMview block automated clients. USPTO was searched by the agent and is clear.
1. https://branddb.wipo.int: search "shaping steps" and "shaping step", then check classes 9, 28 and 41.
2. https://www.tmdn.org/tmview: run the same searches.
3. Save screenshots to `apps/shaping-steps/research/` (or just reply "nothing found").
4. Confirm that the unrelated, unregistered therapy business "Shaping Steps ABA" (Austin, TX) is acceptable.
5. **Yarn Runway** (legal gate attempt 1, 2026-12-02). The agent searched USPTO: there is no "Yarn Runway" mark. Repeat steps 1–3 with these queries: `yarn runway`, `yarnrunway`, `enough yarn`. Then scan live `runway` marks in classes 9, 28 and 41 for any that name knitting, crafts or yarn software. Save screenshots to `apps/yarn-runway/research/`.
6. **Yarn Runway: decide on "RUNWAY".** The USPTO search found two marks to weigh, though neither is identical:
   - **RUNWAY** (Runway AI, Inc., reg. from sn 97220795). Live in class 9/41/42 for AI video-editing software and apps.
   - **PROJECT RUNWAY** (Le Film Distribution / Spyglass, sn 88806280, 87467809 and 99385429). A famous fashion TV franchise, live in class 9/41 for media and video games.

   "Yarn" is descriptive for our app, so "Runway" is the distinctive word. Many unrelated live "… RUNWAY" marks exist alongside each other in class 9/41 (for example SUPER RUNWAY, RUNWAY SDK and CALORIE RUNWAY), which suggests each one is protected only narrowly. The agent's view is that the risk is low to moderate, but it is not a lawyer. You or counsel should either accept the name in writing or order a rename. A rename is cheap now and becomes costly after launch.

7. **Float Rule** (legal gate attempt 1, 2026-12-02). Search "float rule", "floatrule" and "colourwork logic" / "colorwork logic" in all three databases: https://tmsearch.uspto.gov (the agent could not run this one this time), https://branddb.wipo.int and https://www.tmdn.org/tmview. Then scan live `float` marks in classes 9, 28 and 41 for any that cover game or puzzle software. In particular, open USPTO reg. 7077531 (FLOAT, Alpha Co., Ltd., class 9; the agent could not see its goods) and check whether it covers software or games. Save screenshots to `apps/float-rule/research/` (or just reply "nothing found").
8. **Float Rule: accept the name or order a rename.** Web and store searches found no app or mark called "Float Rule". "Float" is a common word in game titles (for example "Float: Puzzle", an iOS tile-filling puzzle by Chengdu Yimiao, and "Float Sort", an Android sorting puzzle by Onetap Global), but none of these is a registered mark the agent could find. In our name "float" is the knitting term the game teaches. The agent's view is that the risk is low, but it is not a lawyer. If step 7 finds nothing that covers games, write "accept Float Rule". Otherwise, order a rename; the uniqueness and legal gates then re-run on the new name.
9. **Round Repeat** (legal gate attempt 1, 2026-12-03). Search "round repeat", "roundrepeat" and "hat & yoke bands" / "hat and yoke" in all three databases: https://tmsearch.uspto.gov, https://branddb.wipo.int and https://www.tmdn.org/tmview. Then scan live `repeat` marks in classes 9, 28 and 41 for any that cover design, craft, knitting or pattern software. The agent found, through public mirrors of USPTO data, REPEAT (Sony Interactive Entertainment, reg. 7757557, class 41, video game tournaments; live) and REPEAT CRAFTER ME (sn 86326270, a crochet pattern blog brand; the agent could not see its status or classes). Please open both. Save screenshots to `apps/round-repeat/research/` (or just reply "nothing found").
10. **Round Repeat: accept the name or order a rename.** Web and store searches found no app or mark called "Round Repeat". "Repeat" and "round" are everyday words that knitters use for exactly what the app does (a pattern repeat, knitting in the round). The agent's view is that the risk is low, but it is not a lawyer. If step 9 finds nothing that covers design or craft software, write "accept Round Repeat". Otherwise, order a rename; the uniqueness and legal gates then re-run on the new name.
11. **Hook Across** (legal gate attempt 1, 2026-12-04). Search "hook across", "hookacross" and "us or uk crochet" in all three databases: https://tmsearch.uspto.gov, https://branddb.wipo.int and https://www.tmdn.org/tmview. Then scan live `hook` / `hooked` marks in classes 9, 28 and 41 for any that cover crochet, craft or pattern software or services. Through public mirrors of USPTO and UK IPO data, the agent found HAPPILY HOOKED (reg. from sn 90365834, live, class 41: online crochet magazine and crochet community) and HOOK (Hook Media, Inc., UK00004197447 and US priority filings from sn 98837843, classes 9/41: music and video software). Please open both. Save screenshots to `apps/hook-across/research/` (or just reply "nothing found").
12. **Hook Across: accept the name or order a rename.** Web and store searches found no app or mark called "Hook Across". "Hook" is the everyday name of the crochet tool, and many crochet apps use it. The nearest is "Hooked - Crochet & Knitting", an iOS app by an individual developer that also switches US/UK terms. The agent found no registered mark for it. The agent's view is that the risk is low, but it is not a lawyer. If step 11 finds nothing that covers crochet or pattern software, write "accept Hook Across". Otherwise, order a rename; the uniqueness and legal gates then re-run on the new name.

## H2. First-release legal sign-off (you or counsel)
1. Read `templates/privacy-policy.md` and `checklists/legal-screen.md` once.
2. Approve or edit the "US states" section in `apps/shaping-steps/store/privacy-policy.md`, the matching "US state privacy rights" section in `apps/yarn-runway/store/privacy-policy.md`, and the same section in `apps/float-rule/store/privacy-policy.md` (all marked HUMAN REVIEW REQUIRED; the wording is nearly identical). The reviewer should answer:
   - Is a "Do Not Sell or Share" link needed?
   - How are Global Privacy Control signals handled?
   - Does the policy work as a notice at collection?
3. When you create AdMob, publish a "US states regulations" message under Privacy & messaging. The policy's opt-out paragraph depends on it.
4. **Round Repeat** (added 2026-12-03, after the approval of item 2). Confirm the "US state privacy rights (including California)" section in `apps/round-repeat/store/privacy-policy.md`. It is word-for-word identical to the float-rule section you approved in item 2 (the agent checked this with a diff). A one-line "approved" is enough.
5. **Hook Across** (added 2026-12-04). Confirm the "US state privacy rights (including California)" section in `apps/hook-across/store/privacy-policy.md`. It is word-for-word identical to the float-rule section you approved in item 2 (the agent checked this with a diff). A one-line "approved" is enough.

## Release preconditions (when you are ready to publish; see gates/compliance.md RP-1 to RP-10)
Play Console ($25, decision #15), AdMob, public policy hosting, support email and developer name, an upload signing key. After that, compliance runs again on the signed bundle.

## Founder response, 2026-12-02 13:16 UTC
"It's good to go" (Vedrox Labs, project chat, in reply to the checklist summary). Recorded as:
- H1-4, H1-6, H1-8: names accepted as-is ("Shaping Steps", "Yarn Runway", "Float Rule").
- H2-1, H2-2: privacy-policy US-state sections approved as written.
- H2-3: still open. It is done when AdMob is created, and is tracked as a release precondition.
- H1-1/2/3/5/7: Founder will run the searches later (decision card, 13:17 UTC). Legal stays BLOCK until they report back.
