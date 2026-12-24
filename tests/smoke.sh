#!/bin/sh
# Bring the state store up under a project of its own on another port, check that it answers and that the vocabulary
# is loaded (lab:OccupiedBy has a cardinality), and take it down again. Needs ontologies beside this repository.
set -eu
cd "$(dirname "$0")/.."
export STATE_STORE_PORT="${STATE_STORE_PORT:-17878}" STATE_STORE_CONTAINER=state-store-smoke
project=state-store-smoke
trap 'docker compose -p $project down -v >/dev/null 2>&1' EXIT
docker compose -p $project up -d
# (not `docker compose wait`: it fails where the vocabulary was loaded before it looks)
status=$(docker wait "$STATE_STORE_CONTAINER-vocabulary")
[ "$status" = 0 ] || { docker logs "$STATE_STORE_CONTAINER-vocabulary"; echo "loading the vocabulary ended with $status"; exit 1; }
query='PREFIX lab: <https://smartproductionlab.aau.dk/semantics/> ASK { GRAPH <https://smartproductionlab.aau.dk/state/vocabulary> { lab:OccupiedBy lab:cardinality "single" } }'
answer=$(curl -fsS -H 'Accept: application/sparql-results+json' --data-urlencode "query=$query" "http://localhost:$STATE_STORE_PORT/query")
echo "$answer" | grep -q '"boolean":true' && echo "state store: up, vocabulary loaded" || { echo "vocabulary missing: $answer"; exit 1; }
