#!/usr/bin/env bash
# Real local-cluster release and a separate operator-fault recovery demonstration.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
PY="${RAGOPS_PY:-python3}"
GOOD_RUN="${1:?Supply the explicitly selected successful candidate run directory}"
BASELINE="${2:?Supply the explicit frozen C baseline suite}"
EVALUATION_JOB="${3:-rahbar-eval-good}"
OUT=eval/results/recovery-20261128
[[ "$(kubectl config current-context)" == minikube ]] || exit 2
mkdir -p "$OUT" traces
exec > >(tee "$OUT/commands.log") 2>&1
bash scripts/eval_wait_job.sh "$EVALUATION_JOB" 3600
for attempt in $(seq 1 60); do [[ ! -f "$GOOD_RUN/job_exit.json" ]] || break; sleep 2; done
"$PY" - "$GOOD_RUN" "$OUT/selected-inputs.json" <<'PY'
import json,sys
from pathlib import Path
root=Path(sys.argv[1]); status=json.loads((root/'job_exit.json').read_text())
assert status['exit_code']==0, status
selected={name:str(root/Path(status[name]).name) for name in ('suite','decision')}
assert all(Path(p).is_file() for p in selected.values())
Path(sys.argv[2]).write_text(json.dumps(selected))
PY
SUITE="$($PY -c 'import json;print(json.load(open("eval/results/recovery-20261128/selected-inputs.json"))["suite"])')"
DECISION="$($PY -c 'import json;print(json.load(open("eval/results/recovery-20261128/selected-inputs.json"))["decision"])')"
CPID=""; LPID=""; GOOD_REV=""; FAULT_ACTIVE=0
cleanup() {
  original_status=$?
  trap - EXIT
  if [[ "$FAULT_ACTIVE" -eq 1 && -n "$GOOD_REV" ]]; then
    echo 'Restoring the known-good release after an interrupted fault demonstration.' >&2
    if kubectl rollout undo deployment/api -n rahbar --to-revision="$GOOD_REV" && kubectl rollout status deployment/api -n rahbar --timeout=240s; then :
    else echo 'Automatic restoration failed; inspect the live Deployment immediately.' >&2; fi
  fi
  [[ -z "$CPID" ]] || kill "$CPID" 2>/dev/null || true
  [[ -z "$LPID" ]] || kill "$LPID" 2>/dev/null || true
  exit "$original_status"
}
trap cleanup EXIT
kubectl port-forward svc/api-candidate -n rahbar 18001:8000 > "$OUT/candidate-forward.log" 2>&1 & CPID=$!
for attempt in $(seq 1 20); do curl -fsS http://127.0.0.1:18001/healthz >/dev/null 2>&1 && break; sleep 1; done
kill -0 "$CPID"
bash scripts/release.sh --candidate rahbar_cand_good --decision "$DECISION" --baseline "$BASELINE" \
  --suite "$SUITE" --policy config/gate.frozen.yaml --golden eval/golden.v1.jsonl \
  --current-api http://127.0.0.1:18001 --out "$OUT/release"
kubectl get deployment api -n rahbar -o json > "$OUT/known-good-deployment.json"
GOOD_REV="$($PY -c 'import json;print(json.load(open("eval/results/recovery-20261128/known-good-deployment.json"))["metadata"]["annotations"]["deployment.kubernetes.io/revision"])')"
bash scripts/ingest_job.sh --collection rahbar_rollback_fault --snapshot-from rahbar_cand_good --image rahbar-indexer:09ac8a21351a-a03 --timeout 180
echo '+ kubectl set env deployment/api -n rahbar CHROMA_COLLECTION=rahbar_rollback_fault TOP_K=1'
FAULT_ACTIVE=1
kubectl set env deployment/api -n rahbar CHROMA_COLLECTION=rahbar_rollback_fault TOP_K=1
kubectl rollout status deployment/api -n rahbar --timeout=240s
kubectl get deployment api -n rahbar -o json > "$OUT/fault-deployment.json"
kubectl port-forward svc/api -n rahbar 18000:8000 > "$OUT/fault-forward.log" 2>&1 & LPID=$!
for attempt in $(seq 1 20); do curl -fsS http://127.0.0.1:18000/healthz >/dev/null 2>&1 && break; sleep 1; done
kill -0 "$LPID"
QUESTION='What CGPA places an undergraduate student on academic warning?'
"$PY" scripts/capture_runtime_query.py --api http://127.0.0.1:18000 --collection rahbar_rollback_fault --question "$QUESTION" --out "$OUT/fault-query.json"
kill "$LPID"; wait "$LPID" 2>/dev/null || true; LPID=""
echo "+ kubectl rollout undo deployment/api -n rahbar --to-revision=$GOOD_REV"
kubectl rollout undo deployment/api -n rahbar --to-revision="$GOOD_REV"
kubectl rollout status deployment/api -n rahbar --timeout=240s
FAULT_ACTIVE=0
kubectl rollout history deployment/api -n rahbar > "$OUT/rollout-history.txt"
kubectl get deployment api -n rahbar -o json > "$OUT/post-undo-deployment.json"
kubectl port-forward svc/api -n rahbar 18000:8000 > "$OUT/post-undo-forward.log" 2>&1 & LPID=$!
for attempt in $(seq 1 20); do curl -fsS http://127.0.0.1:18000/healthz >/dev/null 2>&1 && break; sleep 1; done
kill -0 "$LPID"
"$PY" scripts/capture_runtime_query.py --api http://127.0.0.1:18000 --collection rahbar_cand_good --question "$QUESTION" --out "$OUT/post-undo-query.json"
TRACE="$($PY -c 'import json;print(json.load(open("eval/results/recovery-20261128/post-undo-query.json"))["evidence"]["trace_id"])')"
CODE='import json,pathlib,sys; matches=[r for p in pathlib.Path("/traces").glob("*.jsonl") for line in p.open() if (r:=json.loads(line)).get("trace_id")==sys.argv[1]]; assert len(matches)==1; print(json.dumps(matches[0]))'
kubectl exec deployment/api -n rahbar -- python -c "$CODE" "$TRACE" > "$OUT/post-undo-trace.json"
cp "$OUT/post-undo-trace.json" traces/post-undo.jsonl
"$PY" - "$OUT" <<'PY'
import json,sys
from pathlib import Path
root=Path(sys.argv[1]); trace=json.loads((root/'post-undo-trace.json').read_text())
fault=json.loads((root/'fault-query.json').read_text())['evidence']
assert trace['collection']['name']=='rahbar_cand_good'
assert trace['collection']['embed_digest']=='0a109f422b47e3a30ba2b10eca18548e944e8a23073ee3f3e947efcf3c45e59f'
assert trace['cache_status']=='BYPASS' and trace['trace_id']!=fault['trace_id']
print('VERIFIED: new post-undo trace restores known-good collection and native embedding pin; cache bypassed.')
print('Post-undo trace:',trace['trace_id'])
PY
