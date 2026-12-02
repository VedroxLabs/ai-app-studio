---
gate: qa | compliance | uniqueness | uniqueness-precheck | legal
app: {{slug}}
verdict: PASS | FAIL | BLOCK
reviewer: {{agent name}}
date: {{YYYY-MM-DD}}
attempt: 1
---

# {{Gate}} gate: {{App Name}}

## Verdict
**{{PASS / FAIL / BLOCK}}**: {{one-sentence reason}}

## Checklist results
{{Paste the relevant checklist with each item marked [x], [!] or n/a (reason).}}

## Evidence
- {{command run + result, search performed + date, file:line inspected}}

## Defects (required if not PASS)
1. **{{Short title}}**: {{what is wrong}} → {{exact remediation}} → owner: {{agent}}

## Notes
{{Anything the next gate or the Orchestrator should know.}}
