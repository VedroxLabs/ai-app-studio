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
