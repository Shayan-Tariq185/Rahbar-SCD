# Member 1 integration review at f0db7e0

Reviewed 2026-11-28 against `origin/feat/m1-ragops` commit
`f0db7e09a0cec3973111ef5bd1c0e5c1b5bb4553`. Latest observed dev was
`7b38ff05c6f5aadfee6dc33016b1742f035a09a5`. Review used a temporary isolated
archive, without merging branches, editing M1 source or starting a cluster.
Existing local paper/report changes and the unrelated submission-checker edit
were preserved.

## Completed contributions confirmed

- Current dev was merged into the partner branch.
- Identity/retrieval/ask envelopes and additional trace fields were added.
- Explicit false release authorization and demo policies are now rejected.
- Member 1 reviews for q05-q08 are present with reviewer names, dates and notes.
- Full golden validation passed in the snapshot: 36 total, 31 answerable,
  five unanswerable, seven hard, eight human and eight reviewed synthetic.

## Executed checks and failures

Using the existing WSL Python 3.12 validation environment, from the snapshot root:

```bash
/home/shayantariq/.cache/rahbar-m2-validation-20261125/bin/python -m pytest -q tests/ragops/runtime/test_eval_adapter.py
```

Observed: **two failed**. `test_runtime_identity_structure` produces dimension 1
from an unconfigured MagicMock instead of the asserted 768.
`test_eval_adapter_routes_with_fastapi` tries to mutate the frozen Settings
dataclass and raises FrozenInstanceError before testing the route.

A separate direct call using the actual Settings class, not MagicMock, raised:

```text
AttributeError: 'Settings' object has no attribute 'chunk_size'
```

The identity builder references settings.chunk_size and settings.chunk_overlap,
which are not fields on the actual API Settings class. Fix the implementation
against the real settings/metadata and use concrete typed test objects that expose
these integration errors. Do not merely make the test mocks more permissive.

A temporary negative-test JSON with decision=pass and basic candidate information,
but no release_authorized, was supplied to an LF-normalized temporary copy of the
release script with --dry-run. Observed result:

```text
DRY-RUN PASS: validated release for deploy/api -> collection=rahbar_probe embed=probe-model top_k=3
exit code: 0
```

This is a failed authorization-boundary test, not a successful real evaluation or
release. No rollout/Kubernetes command ran and no test decision was stored under
eval/results. The Windows archive copy had CRLF; the committed script blob had LF.
Ensure M1 Bash entrypoints retain LF in Windows/WSL checkouts as M2 scripts do.

## Blocking source findings

### Actual runtime identity

`api/app/routes/eval_adapter.py` checks for get_collection_metadata, but the actual
ChromaRetriever has no such method. Consequently collection metadata is not read
through that branch. The builder substitutes revision v1, an inventory-file or
collection-name hash, a latest image default, assumed dimensions, and sometimes a
new shortened hash derived from the embedding digest. These must not stand in for
the measured revision, model identity or corpus/vector snapshot.

Read the real committed collection metadata and actual API image/config. Missing
required metadata must be an explicit setup error. Preserve the exact resolved
Ollama digest; do not rehash or truncate it. Publish an actual vector_sha256 from
the writer's immutable snapshot. The current ingestion source does not publish
the corpus_sha256/vector_sha256 keys expected by this adapter/gate.

Provider identity currently includes retrieval top_k inside provider.parameters.
M2 requires provider identity to stay constant across the top-k experiment, so
that change would be rejected as a provider change. Retrieval top_k belongs in
effective pipeline config; provider.parameters must describe actual generation
parameters. Seed support must reflect the real provider's capability and use.

### Exact request capture and fresh evaluation

The added model_request is assembled independently in services/answer.py. The
hosted provider subsequently builds its own request with a system message,
different prompt construction and response_format. The trace object therefore
does not capture that exact outgoing request. Capture the real payload at the
provider boundary before sending, with authorization secrets excluded, and
persist the same request/context used for generation.

The new fresh_embedding/seed request fields are accepted but not forwarded into
the production retrieval/generation calls. The existing embed_query function is
cached and can silently substitute hash/fake vectors on service errors. Measured
evaluation must use fresh real embeddings and surface errors. Likewise remove
the adapter's StubRetriever fallback for measured calls or explicitly reject it
as fixture/error evidence. Do not mark substituted paths as real provenance.

The ask adapter also changes returned trace revision after answer_question has
already persisted the trace. Read the actual identity first and give it to the
serving/tracing path so persisted and returned evidence agree.

### Release validation

Require `release_authorized is True` unconditionally; a missing field must fail.
Require canonical decision=pass and policy_mode=release, rather than accepting
legacy passed=true or defaulting a missing policy mode. Validate the gate schema
and bound baseline/candidate/policy/golden hashes.

The script still only prints the intended current-revision check; it does not
execute a fresh identity comparison. Verify the actual candidate identity before
mutating live. It parses the evaluated API image but does not apply that image;
the rollout must apply the evaluated immutable image and complete effective
configuration together. Confirm maxUnavailable=0, reject stale decisions and
demonstrate undo followed by a new trace with the restored identities.

## Next checkpoint

Member 1 should fix these owned files on her branch, rerun the actual Settings /
HTTP adapter tests and release negative tests, and include runtime tests in CI.
Then re-review the PR before merging and starting the real Batch A baseline.
The eight question reviews no longer block golden validation, but runtime
metadata/page mapping still needs confirmation before freezing golden v1.
