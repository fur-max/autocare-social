# Similar-issue engine — measured results (synthetic data)

Generated: 2026-12-04T15:07:36.107Z by `npm run evaluate:matching`.

Dataset: **synthetic**, 12 root-cause clusters, 144 corpus posts and 48 queries per seed, seeds 2026, 7, 42, 1453, 1923. Values are mean ± standard deviation over seeds.

| Configuration | P@5 | Recall@10 | MRR | nDCG@5 | Empty result lists |
|---|---|---|---|---|---|
| `default` | 0.755 ± 0.022 | 0.598 ± 0.009 | 0.892 ± 0.033 | 0.788 ± 0.017 | 0 |
| `no_symptom_gate` | 0.433 ± 0.036 | 0.288 ± 0.013 | 0.769 ± 0.035 | 0.568 ± 0.027 | 0 |
| `symptom_only` | 0.909 ± 0.017 | 0.663 ± 0.020 | 0.997 ± 0.007 | 0.682 ± 0.017 | 0 |
| `uniform` | 0.712 ± 0.017 | 0.576 ± 0.003 | 0.841 ± 0.027 | 0.760 ± 0.015 | 0 |
| `vehicle_heavy` | 0.663 ± 0.013 | 0.542 ± 0.008 | 0.811 ± 0.021 | 0.724 ± 0.011 | 0 |
| `tags_only_no_text_concepts` | 0.849 ± 0.040 | 0.561 ± 0.014 | 0.950 ± 0.015 | 0.781 ± 0.013 | 0 |
| `text_only_baseline` | 0.774 ± 0.044 | 0.445 ± 0.047 | 0.984 ± 0.024 | 0.610 ± 0.032 | 0 |

Configuration descriptions:

- `default`: Default weights 0.15/0.25/0.20/0.40 with concept detection and symptom gate
- `no_symptom_gate`: Default weights without the minimum-symptom gate
- `symptom_only`: Symptom component only (vehicle and mileage ignored)
- `uniform`: Equal weights 0.25 each
- `vehicle_heavy`: Vehicle-heavy 0.30/0.40/0.20/0.10
- `tags_only_no_text_concepts`: Explicit tags only, no concept detection in text
- `text_only_baseline`: Baseline: plain normalised text similarity (Ochiai) — a "simple text search"

> These figures describe behaviour on synthetic, team-written data. They are not a measurement on real user posts and must not be presented as such.
