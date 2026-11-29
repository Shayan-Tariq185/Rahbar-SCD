# Measured Assignment 03 demonstration

Use [SCREENSHOTS.md](SCREENSHOTS.md) for the existing run and [cluster startup](../../k8s/README.md) for a fresh cluster. The current context/profile is `minikube`, namespace `rahbar`, distro `Ubuntu-22.04`. Do not reapply the runtime overlay just to capture evidence: it can replace release settings.

## Runtime and evidence

`config/runtime-images.json` records API `2124c3713328`, indexer `09ac8a21351a` and evaluator `837ab482ab37` source pins. `scripts/build_recorded_images.sh` rebuilds from those commits. Stage source PDFs with `scripts/stage_batch_a.py` and verified checksums. Real corpus inputs reside on the data-lake PVC; the original A02 collection remains intact.

The immutable v1 A and A+B suites use the same original generator, embeddings, pairs and judge. The short synthetic 2027 policy supersedes the full 2026 handbook only in A+B. The fixed-v1 drift comparison reports the resulting retrieval degradation, not an assumed improvement. See `eval/results/drift-comparison-20261128`.

Coverage v1 failed at 67.5%; v2 passed at 97.5%. Both use the same 40 live questions, embedding pin, cosine cutoff 0.68 and aggregate floor 85%. Seven new questions address human-confirmed gaps; unsupported IT procedures expect abstention. V1 is preserved. Never gate v1 against v2.

## Controlled release

A new A-based C baseline holds generator qwen/qwen3.8-27b, API/evaluator images, v1 inputs, judge and seeds fixed. Baseline top-k is 5; bad is 1; good is 6. The original policy was frozen before candidate outcomes. Account rotation supplies quota without changing model parameters. The top-k 1 gate failed recall and did not alter the live Deployment.

`scripts/complete_controlled_experiment.sh EXPLICIT_BASELINE_RUN_DIR IMMUTABLE_EVAL_IMAGE` runs the bad gate, impossible-latency ConfigMap demonstration, exact policy restore and new good measurement. Unexpected statuses stop the script. `scripts/release.sh` additionally requires exact bound baseline/suite/policy/golden/decision files and a fresh candidate identity; a decision file alone cannot release.

The controlled rollback fault uses its own collection, never the rejected candidate. A fresh cache-bypassed post-undo trace must confirm the previous collection and embedding pin. Actual release/recovery paths enter `report/inputs.json` only after completion.

## Trace evidence and limits

Diagnosis trace: `38b45505c3254c9592715704e9670bb7`. Both-member five-line review remains pending at the user's request.

Injection trace: `b17c227460ce48bc8886ddea7446161d` sanitized the malicious line and returned the synthetic 50 GB quota. Compact trace `10ded7228b9846ba839aef575ccb330f` reveals retained malicious section wording, a hardening limitation. These real requests used the actual ASGI application inside the deployed API image, with an isolated A+B process configuration; they did not modify the serving API configurations. No actual key was disclosed. Reproducer: `scripts/trace_demo_in_pod.py`.

The report is generated from explicit recorded artifacts. Student names/rolls, manual screenshots and the deferred diagnosis review remain human inputs. Initial failed setup/quota/judge attempts are retained separately from successful measured runs.

## Final measured release and recovery

The final run `eval/results/controlled-release-20261129/good-account3/eval-20261129t050357z-86212cb1` completed both passes and passed the unchanged frozen policy. Recall@5 was 0.741935, faithfulness/citation/abstention 1.0, maximum repeat p95 17745 ms. The original latency failure and provider failures remain preserved.

`eval/results/recovery-20261128` contains the actual release audit, operator-fault and restored Deployment objects, fresh queries and command output. Known-good revision 6 was restored as revision 8. Post-undo trace `3fc24086bb7d4d978661835c62138e31` confirms `rahbar_cand_good`, the native embedding digest and cache BYPASS. Both fault and restored queries answered correctly; the demonstration proves configuration recovery.

The expanded v2 suite completed twice separately on A/20b/top-5. It found gap-06 answered instead of abstaining (10/11 correct abstentions); this is documented, not relabelled as a release pass. The final v1 C gate uses its own unchanged inputs and Qwen model.

The runtime overlay is the bootstrap configuration for reproducing the experiments. Reapplying it over the final live release resets serving settings. The committed release audit records the final atomic patch. Chroma request was raised to 1280Mi after measurements, and normal HPA 3-8 was restored.