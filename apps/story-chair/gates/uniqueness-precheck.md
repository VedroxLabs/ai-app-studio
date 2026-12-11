---
gate: uniqueness-precheck
app: story-chair
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Story Chair (working name; rename required)

## Verdict
**PASS with binding conditions, including a required rename.** Text similarity is low against both our portfolio (0.069) and the store (0.214). The loop is distinct. Storyworth and Remento are paid, account-based book products that turn answers into typed or AI-transcribed text. Storied is a genealogy companion. Koe and HereAfter are AI products. Story Chair is a free, offline, senior-first, voice-only daily question delivered through the messenger the family already uses, with no AI. The concept is approved. The name is not.

**Name ruling.** "Story Chair" is **not** confusingly similar to Storyworth. The ratio is 0.57, below the 0.85 hard line, and the only shared part is the generic word "Story". "Worth" and "Chair" do not sound or look alike. That alone would not block it. Two other problems do:
1. **It reads as a kids' product.** "Story chair" or "storytelling chair" is an established early-years classroom term and a children's furniture product. A store search for story apps with grandparents returns almost only children's bedtime-story apps (Bedtime stories with grandma, Story Time Together, Branchlings, Fable Kids and others). CLAUDE.md rule 5 bars anything that appeals primarily to under-13s. A name that places us in the kids' storytime cluster invites the wrong installs and audience questions at review. Under "any doubt → don't ship", that is enough.
2. **The "Story___" namespace is crowded** (Storyworth, Storied, StoryChef, Story Den, Story Creator, Storying, Story Teller). The name would not stand out, and the final gate's "confusingly similar" check would be hard to pass.

## Checklist results
- [x] vs own portfolio < 0.30 (all 10 rows checked: ghar-register 0.069; hook-across 0.062; mix-ledger 0.029; round-repeat 0.023; shaping-steps 0.018; meterless 0.016; host-folio 0.015; pinhole-bench/Needle Hour 0.007; yarn-runway 0.006; float-rule 0.000)
- [x] vs store competitors < 0.40 (highest 0.214 vs Storied: Family History; Storyworth 0.177; HereAfter AI 0.172; Remento 0.130; Talk to Koe 0.120)
- [x] Name similarity < 0.85 vs every own and listed store app (highest 0.57 vs Storyworth; 0.43 vs HereAfter AI; own highest 0.38 vs Host Folio). Below the hard line, but not distinct. See the name ruling and condition 1.
- [x] Manual review vs store:
  - Storyworth: weekly emailed prompts, typed or phone-transcribed answers, printed book, $69–$199. The paid book and the text are its product. We have no book, no account and no text.
  - Remento: voice/video answers, then AI transcripts edited into a book. We have no AI and no transcription; the voice is the artifact.
  - Storied: genealogy account, family tree, AI StoryAssist, membership.
  - Talk to Koe and SpeakDiary: personal voice diaries with no prompts for elders and no family delivery. Koe adds AI insights by subscription.
  - Corrido: a family platform with an account and personal-data collection.
  - HereAfter AI: interview prompts that build an AI voice avatar.
  - The shared element is "prompts for life stories", which is decades old and generic. The differentiator is real: senior-grade accessibility, a three-tap loop, Hindi plus English original decks, local AAC, share-sheet delivery, free and offline.
- [x] Manual review vs own apps and batch siblings: no shared function. Ghar Register shares only the Hindi/English, offline and share-sheet card vocabulary (hence the 0.069 and 0.103 scores). Only Story Chair uses the microphone.

## Evidence
- `python3 scripts/similarity_check.py apps/story-chair/concept.md --registry studio/registry/concepts.csv --competitors apps/story-chair/research/competitors.csv` → Verdict: PASS, exit 0 (2026-12-05)
- All registry rows were compared by calling `similarity_check.compare` directly. The figures are above.
- Web search for `"Story Chair" app` (2026-12-05): no app with this exact name. Results were Story Hall, StoryChef, Story Den, Story Creator, Storying and Story Teller.
- Web search for `"story chair" classroom preschool` (2026-12-05): storytelling chairs sold as preschool and classroom furniture, and teacher articles on using a "story chair" with young children.
- Web search for `play.google.com "Story Chair" grandparents stories app` (2026-12-05): results are dominated by children's bedtime-story apps.
- Web search for rename candidates `"Bolo Ji"`, `"Baithak Voice"`, `"Aangan Voice"` (2026-12-05): no app named Baithak Voice or Aangan Voice. "Bolo" is Google's children's reading app (Bolo, later Read Along), so it is excluded.
- Name ratios for the candidates against the CSV competitors and our new siblings: Aangan Voice max 0.40 (SpeakDiary), Baithak Voice max 0.42 (Talk to Koe), Daily Telling max 0.42 (Talk to Koe).
- Palette check (CIE76 ΔE): marigold #F2A900 is ΔE 13.8 from Mix Ledger's amber and 6.1 from Ghar Register's turmeric. Ghar Register is required to move its accent, so Story Chair keeps marigold.

## Notes
- **Binding conditions for spec/build (all must hold, or the final gate will BLOCK):**
  1. **Rename before the listing; required.** The new name must:
     - not start with or contain "Story", "Tale", "Kahani", "Bedtime", "Bolo" or "Memoir";
     - avoid "Memory" and "Yaad" (too close to the memory-loss and dementia claims the listing must avoid);
     - not echo a film or song title (for example, nothing on "Kissa Kursi");
     - read as an adult, older-person product;
     - have a ratio < 0.50 against every name in research/competitors.csv and the registry.

     Proposed names, in order of preference:
     - **Baithak Voice** (the family sitting room). Ratio 0.42.
     - **Aangan Voice** (the courtyard). Ratio 0.40.
     - **Daily Telling**. Ratio 0.42. This is an English fallback if the Hindi words test poorly.

     product-spec picks one, updates the registry `name` column (the slug may stay `story-chair`), runs a store name search and re-runs `similarity_check.py`. "Story" may appear in the short and full description, never in the title.
  2. **No AI and no transcription, ever in v1.** No speech-to-text, summaries, "AI questions" or voice cloning. The recording is the product. Adding any of these moves the app into the Remento, Koe and HereAfter cluster.
  3. **No book, no account, no cloud.** No printed or PDF memoir book, no sign-in, no server. That is the Storyworth, Remento and Storied business. The zip "send all" export is fine.
  4. **The question decks are original.** The roughly 730 prompts (365 Hindi and 365 English) are written fresh. They must not be copied or lightly paraphrased from the published question lists of Storyworth, Remento, StoryCorps or any "questions to ask your grandparents" list. The content set is unique to this app and not reused in any other studio app. The quota is at least 300 per language at v1.
  5. **No kids positioning anywhere.** No children, toys or cartoon art in the icon, screenshots or feature graphic. No "bedtime" or "stories for kids" wording. The storyteller in screenshots is an older adult, and the target audience is declared 18+. Grandchildren may be mentioned only as listeners in the family group.
  6. **The three-tap home loop is the entry point.** First run after the setup screen opens on today's question with the record button. The My Stories shelf is secondary.
- For the legal gate: Storyworth, Remento and StoryCorps are trademarks. Store copy must not compare by name or use "Storyworth alternative" as a keyword.
- The final gate must be run independently, with the icon hash compared once art exists. Armchair with a sound wave is fine. It must not look like a children's reading chair.

## Addendum 1 (2026-12-06): second rename after legal H1-24

**Trigger.** The legal gate (`gates/legal.md`, H1-24) found a live "Baithak" app (ByteBeetle Technology Private Limited, India; Hindi/English chat and live voice rooms). The distinctive word, the market and the medium are the same, so "Baithak Voice" is withdrawn. The concept verdict (PASS) and binding conditions 2–6 are unchanged. Condition 1 now also requires a web and Play search on the **distinctive word on its own**, not just the full name. Missing that is why the original precheck did not catch "Baithak".

**Ruling: the new name is `Roz Ek Sawal` ("one question every day").** Hindi title: **रोज़ एक सवाल**. Proposed applicationId: `com.vedroxlabs.roz_ek_sawal`. The slug stays `story-chair`. The registry `name` column was updated on 2026-12-06. Store title pattern: `Roz Ek Sawal: Voice Diary` or a similar descriptive subtitle. "Story" may appear in the descriptions but never in the title. No "quiz", "GK" or "exam" wording anywhere, so the app is not filed alongside quiz apps.

### Candidates

| Candidate | Max name ratio (registry + competitors.csv, excluding our withdrawn name) | Search result | Ruling |
|---|---|---|---|
| Aangan Voice | 0.40 (SpeakDiary) | **"Aangan: Indian Kids Stories"** (App Store id6790282038, Education): a narrated bedtime-story app for young children with Panchatantra, Krishna and Akbar-Birbal tales, offline. There is also **The Aangan Trust**, a Mumbai child-protection NGO, and "Chahakta Aangan Foundation" on Play. "Aangan" also evokes *anganwadi* (child-care centres). | **REJECT.** Same distinctive word as a live Indian kids' audio-story app. It reads as a kids' product, which breaks rule 5 and condition 1. |
| Daily Telling | 0.42 (Talk to Koe) | No app or mark with the exact name. However, the "Tell" namespace in this exact function is crowded: **"Tell Me Your Story: Connect"** (Lifestyle, 4+) sends a parent one question at a time with audio answers and a keepsake book; **"TELL - A world of stories"** (Tell Technologies, Books, 4+) is a children's and family story app with interview recording; "TellMeYourStory Memoir Books" also exists. | **REJECT.** Same problem as "Story___": it sits next to a direct functional competitor and a kids' story app. Under "any doubt → don't ship", it would not pass the final gate's confusingly-similar check. |
| **Roz Ek Sawal** | **0.417 (Round Repeat)**; store max 0.25 (HereAfter AI) | No app, company or mark named "Roz Ek Sawal" / "रोज़ एक सवाल". "Ek Sawal" on Play: none. "Sawal/Sawaal" in Indian voice, social and family apps: none (results were Vokal, Khul Ke, Mobile Vaani, Kutumb, Bolkar and Hoote, none of which use the word). The nearest phrases are the "Aap Ke Sawal" podcast (different phrase, different medium) and the generic "Aaj ka sawal" quiz phrasing, which we avoid. English-language "one question a day" journal apps (One Question a Day - Diary, DailyQ, TodayQuestion) do not share the Hindi words. | **PASS.** An adult, plain-Hindi descriptive name. It is not childlike, has no "Story", "Tale", "Kahani", "Bolo", "Memory" or "Yaad", and echoes no film or song title. |

Other names screened by ratio only and not taken forward: Chaupal Voice, Dalaan Voice, Verandah Voice, Jharokha Voice (all 0.59–0.67 vs the withdrawn "Baithak Voice", and they keep the "___ Voice" pattern), Aaj Ka Sawal (a quiz phrase), Voice Heirloom ("Heirloom 4 Life" exists).

### Searches (2026-12-06, web search)
- `"Aangan" app India voice OR audio OR family`: Aangan: Indian Kids Stories (id6790282038); Raj Aangan (a Rajasthan government portal).
- `"Aangan" Google Play app`: Chahakta Aangan Foundation (NGO app); no voice or social app.
- `Aangan Trust NGO children India`: The Aangan Trust (child protection, Mumbai).
- `"Daily Telling" app`, `play.google.com "Daily Telling"`, `"Daily Telling" trademark OR company OR podcast OR voice`, `"DailyTelling" OR "Daily Tellings" app family grandparents voice India`: no exact match; TELL (id1497729889) surfaced.
- `"Telling" app voice recording family stories Google Play`: Tell Me Your Story: Connect (id6754656872), TellMeYourStory Memoir Books, TELL.
- `"Roz Ek Sawal" app OR channel OR podcast`: no match ("Aap Ke Sawal" podcast only).
- `"रोज़ एक सवाल" OR "roz ek sawaal" app`: no match (Al-Roznama, One Question a Day - Diary, DailyQ, TodayQuestion).
- `"Ek Sawal" app Google Play`: no match.
- `"Sawal" OR "Sawaal" app India voice OR social OR family OR community`: no app using the word.
- Limits: this was a web search only. IP India and the Play in-store search were not queried directly, so the legal gate still owns the trademark search for ROZ EK SAWAL in classes 9, 38 and 41.

### Similarity re-run (2026-12-06)
- `python3 scripts/similarity_check.py apps/story-chair/concept.md --registry studio/registry/concepts.csv --competitors apps/story-chair/research/competitors.csv` → **Verdict: PASS, exit 0**. Own max text 0.068 (Ghar Register); store max text 0.217 (Storied). Note: the script takes the name from the concept.md title, which still says "Baithak Voice".
- A direct `compare()` with name = "Roz Ek Sawal" → PASS. Highest name ratio vs own apps is 0.417 (Round Repeat) and vs store apps 0.25 (HereAfter AI), all below 0.50. Text scores are unchanged.

### Follow-ups (owners)
- product-spec / market-analyst: retitle concept.md and spec.md as "Roz Ek Sawal".
- flutter-builder: change the app label to Roz Ek Sawal / रोज़ एक सवाल and the applicationId to `com.vedroxlabs.roz_ek_sawal`. Data-safety, policy and listing follow.
- legal-screen: re-run section 1 for the new name. The final uniqueness gate re-checks the name, and the icon if it changes.
