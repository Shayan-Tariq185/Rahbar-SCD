# Screenshot commands

Use **Windows PowerShell**. First set the working directory:

```powershell
Set-Location -LiteralPath 'C:\Users\PC\Desktop\5th Semester\Software Construction and Development\Assignment-2\tmp\integrated-evidence'
```

Save captures in `report\appendix\`. Capture the command and its actual output in the full terminal window. If output needs several screens, save consecutive captures with the same label and suffixes `-1`, `-2`. The completed commands below read existing evidence; they do not rerun the experiments.

## A1 document verification

```powershell
Get-Content 'eval\results\verification-b-20261128\verification.md' -Encoding UTF8
```

Save as `A1-verification-1.png` etc. Include all four checks and document decisions.

## A2 and F2 ingestion zero embeddings

```powershell
wsl -d Ubuntu-22.04 --exec kubectl get job ragops-ingest-1795876857-21933 -n rahbar
wsl -d Ubuntu-22.04 --exec kubectl logs job/ragops-ingest-1795876857-21933 -n rahbar --tail=27
```

Save as `A2-zero-embeddings.png`.

## B1 evaluation both complete passes

```powershell
Get-Content 'eval\results\baseline-a-20261128\eval-20261128t145145z-7222c9f3\suite-20261128T145225Z-3a48878c.md' -Encoding UTF8
```

Save as `B1-evaluation-1.png` etc. Include module, component, E2E and repeat deltas.

## E1 coverage before expansion

```powershell
Get-Content 'eval\results\coverage-before-20261128\eval-20261128t171041z-a30234b6\coverage-20261128T171048Z-58751684.md' -Encoding UTF8
```

Save as `E1-coverage-before.png`. The measured 67.5 percent is an intentional recorded below-floor outcome.

## E2 coverage after expansion

```powershell
Get-Content 'eval\results\coverage-after-20261128\eval-20261128t171133z-2f0ecbbb\coverage-20261128T171140Z-60a562ea.md' -Encoding UTF8
```

Save as `E2-coverage-after.png`. It shows 97.5 percent with unchanged cutoff and floor.

## D1 full compact trace

```powershell
wsl -d Ubuntu-22.04 --exec python3 scripts/trace_show.py 10ded7228b9846ba839aef575ccb330f --traces-dir traces --json
```

Save consecutive complete captures as `D1-full-trace-1.png` etc. This real compact request used the application ASGI route inside the deployed API image with isolated A+B configuration.

## D2 reconstruct exact evidence and prompt

```powershell
wsl -d Ubuntu-22.04 --exec python3 scripts/trace_show.py 10ded7228b9846ba839aef575ccb330f --traces-dir traces
```

Save as `D2-reconstruction-1.png` etc. Keep both original evidence and outgoing prompt readable.

## D4 injection handling

```powershell
wsl -d Ubuntu-22.04 --exec python3 scripts/trace_show.py b17c227460ce48bc8886ddea7446161d --traces-dir traces
```

Save the guardrail action and actual 50 GB answer in `D4-injection-1.png` etc. The source is a synthetic test policy. A separate compact trace shows a limitation: section metadata can retain malicious wording, even after body sanitation.

## Remaining captures

## C1 failed quality gate

```powershell
Get-Content 'eval\results\controlled-release-20261128\bad\eval-20261128t173037z-76a6c34b\gate-20261128T174201Z-1357c177.md' -Encoding UTF8
wsl -d Ubuntu-22.04 --exec kubectl get job rahbar-eval-bad -n rahbar
```

Save as `C1-failed-gate.png`. The Job failed with actual exit 1 because recall@5 was 0.354839, below 0.721935. This is the intended measured rejection.

## F3 blocked rollout

```powershell
wsl -d Ubuntu-22.04 --exec /home/shayantariq/.cache/rahbar-m2-validation-20261125/bin/python scripts/check_no_rollout.py --before eval/results/controlled-release-20261128/live-before-bad.json --after eval/results/controlled-release-20261128/live-after-bad.json
```

Save as `F3-blocked-rollout.png`; both observed template and revision checks are True.

## F1 actual cluster objects

```powershell
wsl -d Ubuntu-22.04 --exec kubectl get all,pvc,configmap,cronjob,job -n rahbar
```

Save consecutive complete captures as `F1-cluster-1.png` etc. Historical failed Jobs remain visible; the below-floor coverage and rejected candidate are intentional recorded failures.

## F5 resource measurement optional extra

```powershell
Get-Content 'eval\results\resources-20261128\summary.md' -Encoding UTF8
```

Save as `F5-resource-samples.png` if desired. These are observed windowed samples, not exact instantaneous peaks.

## Still in progress

## F2 ConfigMap demonstration and original restoration

```powershell
Get-Content 'eval\results\controlled-release-20261128\configmap-demo-change.txt' -Encoding UTF8
Get-Content 'eval\results\controlled-release-20261128\good-demo\eval-20261128t174215z-cb0334e0\gate-20261128T180136Z-e6543151.md' -Encoding UTF8
```

Save consecutive complete captures as `F2-config-demo-1.png` etc. The full suite passed its quality floors but failed the deliberately impossible 0 ms latency limit.

```powershell
wsl -d Ubuntu-22.04 --exec kubectl get configmap release-gate -n rahbar -o yaml
wsl -d Ubuntu-22.04 --exec kubectl get jobs rahbar-eval-good-demo rahbar-eval-good-final -n rahbar -o custom-columns=NAME:.metadata.name,IMAGE:.spec.template.spec.containers[0].image
```

Save as `F2-config-restored-1.png` etc. The original 31055.004652502248 ms budget is restored and both evaluator images are identical. The successful outcome must additionally be captured from C2 once a real passing run completes; restoration alone is not a pass.

## Additional unseen-document rehearsal optional

```powershell
wsl -d Ubuntu-22.04 --exec kubectl get job ragops-scheduled-rehearsal-20261128 -n rahbar
wsl -d Ubuntu-22.04 --exec python3 scripts/trace_show.py 425dfb720d4b40f18034efbcdd095902 --traces-dir traces
```

This completed scheduled-template Job and real query returned Cedar42 from the newly added synthetic document in rahbar_scheduled. It does not change any frozen experiment collection. Save as `F2-unseen-rehearsal-1.png` etc if desired.

## Pending final runtime captures

C2, successful evaluation, ConfigMap flip, rollout/undo and final metrics commands will be added after their actual outcomes are recorded.

## Expanded golden v2 regression

Run in PowerShell from the integration working directory:

```powershell
Get-Content 'eval\results\final-v2-20261129\eval-20261129t044359z-e5e75be4\suite-20261129T044529Z-0ad625ec.md' -Encoding UTF8
wsl -d Ubuntu-22.04 --exec kubectl get job rahbar-eval-final-v2 -n rahbar
```

Save as `E3-expanded-regression-1.png` etc. Actual exit 0 means the complete two-pass baseline capture finished. It is not a release gate pass: abstention correctness is 10/11, so the additional unsupported login-support question exposes a remaining limitation.
## F4 API stdout and metrics

After final recovery, open a PowerShell window in the integration working directory:

```powershell
wsl -d Ubuntu-22.04 --exec kubectl port-forward svc/api -n rahbar 8000:8000
```

Keep it open. In a second PowerShell window in the same directory:

```powershell
curl.exe --fail --silent http://127.0.0.1:8000/healthz
curl.exe --fail --silent http://127.0.0.1:8000/readyz
curl.exe --fail --silent http://127.0.0.1:8000/metrics | Select-String '^rahbar_(requests_total|abstentions_total|injection_attempts_total|stage_latency_seconds_count|top1_similarity_count)'
```

Save as `F4-metrics-1.png` etc. These commands display the current serving pod's counters; replicas have separate counters.
## Final C2 passing gate and F2 successful evaluation

PowerShell working directory:
`C:\Users\PC\Desktop\5th Semester\Software Construction and Development\Assignment-2\tmp\integrated-evidence`

```powershell
Get-Content 'eval\results\controlled-release-20261129\good-account3\eval-20261129t050357z-86212cb1\gate-20261129T052238Z-b406f1d6.md' -Encoding UTF8
wsl -d Ubuntu-22.04 --exec kubectl get job rahbar-eval-good-account3 -n rahbar
```

Save as `C2-passed-gate.png`.

```powershell
wsl -d Ubuntu-22.04 --exec kubectl logs job/rahbar-eval-good-account3 -n rahbar --tail=18
```

Save as `F2-successful-eval.png` (split sequentially if needed).

## Final F3 rollout and undo

```powershell
Get-Content 'eval\results\recovery-20261128\commands.log' | Select-String 'deployment|trace_id=|rollout undo|VERIFIED|Post-undo'
wsl -d Ubuntu-22.04 --exec kubectl rollout status deployment/api -n rahbar
wsl -d Ubuntu-22.04 --exec kubectl rollout history deployment/api -n rahbar
```

Save sequential complete captures as `F3-recovery-1.png` etc. This displays the recorded actual rollout and undo; do not trigger another undo for screenshots.

```powershell
$t = Get-Content 'eval\results\recovery-20261128\post-undo-trace.json' -Raw | ConvertFrom-Json
$t | Select-Object trace_id,collection,config,cache_status,outcome,error | ConvertTo-Json -Depth 5
```

Save as `F3-post-undo-trace.png`. Correct collection: rahbar_cand_good; top_k: 6; cache: BYPASS; native embedding digest restored.

## Final F4 actual JSON trace on stdout

```powershell
$logs = wsl -d Ubuntu-22.04 --exec kubectl logs -n rahbar -l app=rahbar-api --since=2h --tail=-1
$record = $logs | Where-Object { $_ -match 'query_trace' } | Select-Object -Last 1
if (-not $record) { throw 'No trace record found; generate a new query before capturing.' }
$record | ConvertFrom-Json | Select-Object ts,level,logger,msg,request_id,trace_id | ConvertTo-Json
```

Save as `F4-json-stdout.png`. This explicitly projects fields from the real Kubernetes stdout record; the full trace is already in the D1 appendix and the post-undo JSON artifact. Then capture the metrics commands in the earlier F4 section.
## Rebuild the submission PDF after filling names and adding screenshots

Save and close the edited DOCX first. In PowerShell from the integration working directory:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\finalize_report.ps1
```

This uses installed Word and the existing managed Python runtime, exports the body, refuses more than eight body pages, and appends every actual PNG/JPG in report/appendix. It updates report/Assignment03_Report.pdf. No screenshot is invented. Commit the edited report and new screenshots before merging PR #33.