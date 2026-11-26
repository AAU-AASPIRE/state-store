#!/bin/sh
# Load the lab vocabulary into the state store's vocabulary graph, replacing what was there: the files of
# ontologies/Vocabulary (capabilities.ttl, skills.ttl, commands.ttl), one after the other into one graph.
#   STATE_STORE_URL   the store (default http://localhost:7878)
#   VOCABULARY_DIR    the folder of the .ttl files (default /vocabulary, as compose mounts it)
set -eu
store="${STATE_STORE_URL:-http://localhost:7878}"
dir="${VOCABULARY_DIR:-/vocabulary}"
graph="https%3A%2F%2Fsmartproductionlab.aau.dk%2Fstate%2Fvocabulary"
until curl -fsS -o /dev/null "$store/query?query=ASK%7B%7D"; do sleep 1; done
method=PUT
for file in "$dir"/*.ttl; do
    curl -fsS -X "$method" -H "Content-Type: text/turtle" --data-binary @"$file" "$store/store?graph=$graph"
    method=POST
    echo "loaded $(basename "$file")"
done
echo "vocabulary loaded"
