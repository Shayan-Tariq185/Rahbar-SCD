# Current Assignment 03 status

PR #33 contains both members' current work; no merge has been performed.

- A complete: 13 Batch B documents, 5 indexed, 7 quarantined, 1 archived. Unchanged, changed, deleted and restored proofs preserve baseline originals.
- B complete: actual human questions, reviews and answer labels; A and A+B evaluated twice with frozen v1 inputs.
- C complete: top-k 1 failed recall without rollout. Final top-k 6 passed the original frozen policy: recall 0.741935, faithfulness/citations/abstention 1.0, worst p95 17745 ms. Earlier latency/provider failures remain recorded.
- D measured: full traces, prompt reconstruction, 570-query simulated-window summary and injection handling. Malicious section metadata remains a hardening limitation. The separate five-line human diagnosis review was deferred by the user; no approvals are invented.
- E complete: coverage 67.5% before and 97.5% after. V2 regression completed twice and exposed one unsupported-question abstention limitation (10/11 correct).
- F complete: persistent objects, scheduled-ingestion rehearsal and resource measurements. Release to revision 6 and operator-fault rollback succeeded. Fresh trace 3fc24086bb7d4d978661835c62138e31 proves restored collection/embed pin with cache BYPASS. Chroma request is now 1280Mi; normal HPA range 3-8 is restored.
- G: measured DOCX and PDF with 28 actual screenshots are assembled. Gate/recovery/stdout/metrics screenshots are included. The combined ConfigMap demo/restoration screenshot is also included; all listed screenshot captures are present. Fill the intentionally blank student identities.

See DEMO.md, SCREENSHOTS.md and report/inputs.json for controls and explicit evidence paths. The v2 baseline capture is not release authorization; the v1 controlled candidate has its own actual passing gate.