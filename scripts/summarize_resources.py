"""Summarize actual kubectl-top samples and recorded workload resource settings."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path


def role(pod: str) -> str | None:
    for prefix, name in (("api-candidate-", "candidate_api"), ("api-", "live_api"),
                         ("chroma-", "vector_store"), ("ragops-ingest-", "ingestion_worker"),
                         ("rahbar-eval-", "evaluation_worker")):
        if pod.startswith(prefix):
            return name
    return None


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile", action="append", required=True, type=Path)
    parser.add_argument("--objects", required=True, type=Path)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    profiles = []
    maxima: dict[str, dict] = {}
    for path in args.profile:
        groups: dict[str, dict] = {}
        for line in path.read_text().splitlines():
            parts = line.split()
            if len(parts) != 4 or not (name := role(parts[0])):
                continue
            if not re.fullmatch(r"[0-9.]+m?", parts[2]) or not re.fullmatch(r"[0-9.]+(?:Ki|Mi|Gi)?", parts[3]):
                continue
            cpu = float(parts[2][:-1]) if parts[2].endswith("m") else float(parts[2]) * 1000
            memory = re.fullmatch(r"([0-9.]+)(Ki|Mi|Gi)?", parts[3])
            assert memory is not None
            mib = float(memory[1]) * {"Ki": 1/1024, "Mi": 1, "Gi": 1024, None: 1/1048576}[memory[2]]
            item = groups.setdefault(name, {"observations": 0, "max_cpu_millicores": 0.0, "max_memory_mib": 0.0})
            item["observations"] += 1
            item["max_cpu_millicores"] = max(item["max_cpu_millicores"], cpu)
            item["max_memory_mib"] = max(item["max_memory_mib"], mib)
        if not groups:
            raise ValueError(f"No actual container samples in {path}")
        profiles.append({"path": str(path), "containers": groups})
        for name, item in groups.items():
            target = maxima.setdefault(name, {"max_cpu_millicores": 0.0, "max_memory_mib": 0.0})
            for key in target:
                target[key] = max(target[key], item[key])
    settings = {}
    for obj in json.loads(args.objects.read_text())["items"]:
        name = obj["metadata"]["name"]
        name = {"api": "live_api", "api-candidate": "candidate_api", "chroma": "vector_store"}.get(name, role(name))
        if name:
            settings[name] = obj["spec"]["template"]["spec"]["containers"][0]["resources"]
    result = {"provenance": "real", "profiles": profiles, "maxima": maxima, "recorded_settings": settings,
              "limitations": "kubectl top uses windowed samples, not exact instantaneous peaks. One isolated 64-page handbook ingestion ran during the ConfigMap demonstration; timing includes shared local-resource contention. Failed empty-index setup and earlier legacy-API samples are retained separately and excluded from these sizing maxima."}
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "summary.json").write_text(json.dumps(result, indent=2) + "\n")
    lines = ["# Measured resource samples", "", "| Container role | Max sampled CPU m | Max sampled MiB | Requests | Limits |", "| --- | ---: | ---: | --- | --- |"]
    for name, values in maxima.items():
        config = settings.get(name, {})
        lines.append(f"| {name} | {values['max_cpu_millicores']:g} | {values['max_memory_mib']:g} | {config.get('requests', {})} | {config.get('limits', {})} |")
    lines += ["", result["limitations"]]
    (args.out / "summary.md").write_text("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
