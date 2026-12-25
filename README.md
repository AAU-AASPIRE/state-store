# state-store

The state store of an AASPIRE line: one SPARQL 1.1 store (Oxigraph) holding the line's current symbolic state, which
the planners and the behaviour tree read with queries (`aaspire-internal/docs/execution-plan.md`, 4.1, D3, D36, D37).
Its own repository so that each line's stack, and each publication's, can include the same one.

**Who writes what.** The DMP (aas-camel-dmp) writes *observed* state: each variable of an asset's
`Variables/Knowledge` that an AIMC mapping sinks into (a station's `OccupiedBy` from its process queue, a shuttle's
`AbsoluteX`/`AbsoluteY`), with the mapping as its source. The behaviour tree writes *asserted* state: the effects of
the actions it runs on its own unit (`ContentVolume`, `HeldBy`, …). *Derived* state (`Location`) is never stored;
queries compute it, by the rule in the variable's `Derivation`. What each variable is, is declared in the asset's Knowledge and in the lab vocabulary.

| Graph | What |
| --- | --- |
| `https://smartproductionlab.aau.dk/state` | The current state: one statement per subject, property and value, with who wrote it |
| `https://smartproductionlab.aau.dk/state/vocabulary` | The lab vocabulary (`AAU-AASPIRE/ontologies`, `Vocabulary/*.ttl`), loaded on every start |

| Where | What |
| --- | --- |
| `compose.yaml` | The store (`http://state-store:7878` in the stack, `localhost:7878` from the host) and the vocabulary loader |
| `scripts/load_vocabulary.sh` | Load the vocabulary into its graph (the loader's script; also by hand) |
| `tests/smoke.sh` | Up on another port, answers, vocabulary loaded, down |

```bash
docker compose up -d                   # with AAU-AASPIRE/ontologies beside this repository (or ONTOLOGIES_DIR)
tests/smoke.sh
```

The data is in the volume `state-store-data`; a scheduled `oxigraph dump` and its restore are not set up yet
(execution plan, open question 26). Moved from AP2030-UNS's compose on 26 Nov 2026. Part of
[AASPIRE](https://github.com/AAU-AASPIRE/aaspire).
