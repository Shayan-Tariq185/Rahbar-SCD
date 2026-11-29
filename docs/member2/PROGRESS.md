# Current Assignment 03 status

This supersedes early audit/handoff status. PR #33 is draft; no merge was performed.

- A1 complete: 13 B documents; 5 indexed, 7 quarantined, 1 archived; four checks with reasons.
- A2 complete: zero-embedding unchanged run and real changed/deleted/restored sandbox proofs. Baseline original hashes preserved.
- B complete: 36 v1 questions, 8 genuinely human-written, 8 actual synthetic reviews and 8 real human answer labels; A and A+B each evaluated twice with fixed v1 inputs.
- C in progress: fresh A-based baseline complete; top-k 1 failed recall and did not change the live template/revision. Top-k 6 ConfigMap demo completed as expected. The first original-policy run passed quality but failed latency; subsequent attempts hit provider errors/quota. Fresh account-3 retry is queued behind the expanded regression, with the original policy unchanged.
- D measured: exact traces, prompt reconstruction and injection handling captured. Section-metadata sanitation is a limitation. Both-member five-line diagnosis review was deferred by the user, not invented.
- E complete: fixed live set/model/policy gave 67.5% before and 97.5% after seven new questions. V2 contains 43 questions. Final v2 regression is running on the original A/20b/top-5 baseline.
- F in progress: real objects/PVCs/Jobs/ConfigMap and isolated scheduled writer installed. Corrected API retains three replicas. Measured resource profiles and a successful isolated scheduled-ingestion/query rehearsal are recorded; successful release/undo evidence remains pending. Legacy reindex is suspended to prevent an unsynchronized writer during experiments.
- G in progress: editable draft rendered and visually inspected at eight body pages. Twenty actual manual screenshots are present. Release/v2 measured fields remain pending; Student 1/Student 2 and blank roll fields are intentional user placeholders.

See DEMO.md, SCREENSHOTS.md and report/inputs.json for actual commands, controls and explicit evidence paths. No unexecuted outcome is treated as successful.
