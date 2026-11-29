# Measured resource samples

| Container role | Max sampled CPU m | Max sampled MiB | Requests | Limits |
| --- | ---: | ---: | --- | --- |
| live_api | 27 | 69 | {'cpu': '100m', 'memory': '128Mi'} | {'cpu': '500m', 'memory': '256Mi'} |
| candidate_api | 54 | 75 | {'cpu': '100m', 'memory': '128Mi'} | {'cpu': '500m', 'memory': '256Mi'} |
| vector_store | 135 | 1087 | {'cpu': '200m', 'memory': '512Mi'} | {'cpu': '1', 'memory': '1536Mi'} |
| evaluation_worker | 36 | 42 | {'cpu': '100m', 'memory': '128Mi'} | {'cpu': '1', 'memory': '512Mi'} |
| ingestion_worker | 472 | 143 | {'cpu': '250m', 'memory': '512Mi'} | {'cpu': '1', 'memory': '1536Mi'} |

kubectl top uses windowed samples, not exact instantaneous peaks. One isolated 64-page handbook ingestion ran during the ConfigMap demonstration; timing includes shared local-resource contention. Failed empty-index setup and earlier legacy-API samples are retained separately and excluded from these sizing maxima.
