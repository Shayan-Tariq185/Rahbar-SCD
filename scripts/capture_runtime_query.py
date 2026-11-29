"""Capture a fresh real production-path query and verify its target collection."""
from __future__ import annotations

import argparse
from dataclasses import asdict
from pathlib import Path

from eval_bootstrap import ROOT  # noqa: F401
from ragops.evalsuite.clients import HttpApiClient
from ragops.evalsuite.io import write_json


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--api", required=True)
    parser.add_argument("--question", required=True)
    parser.add_argument("--collection", required=True)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    client = HttpApiClient(args.api)
    identity = client.identity()
    if identity.collection != args.collection:
        raise ValueError("API is serving a different collection")
    evidence = client.ask(args.question, use_cache=False, seed=42)
    if evidence.retrieval.identity.collection != args.collection:
        raise ValueError("answer collection differs from requested release")
    write_json(args.out, {"provenance": "real", "provider": client.metadata["provider"],
                          "evidence": asdict(evidence)})
    print(f"trace_id={evidence.trace_id}; collection={args.collection}; cache_hit={evidence.cache_hit}")
    print(evidence.answer)


if __name__ == "__main__":
    main()
