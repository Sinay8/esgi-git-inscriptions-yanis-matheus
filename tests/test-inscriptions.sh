#!/usr/bin/env bash
set -u

echec=0

verifier_cas() {
    local nom="$1"
    local journal_restaurations="$2"
    local verdict_attendu="$3"
    local code_attendu="$4"

    local sortie
    sortie=$(bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production "$journal_restaurations" 2>&1)
    local code=$?

    if [ "$code" -eq "$code_attendu" ] && printf '%s\n' "$sortie" | grep -q "$verdict_attendu"; then
        printf '[OK] %s (verdict=%s, code=%s)\n' "$nom" "$verdict_attendu" "$code"
    else
        printf '[ECHEC] %s : attendu (%s, code %s), obtenu (code %s) -> %s\n' \
            "$nom" "$verdict_attendu" "$code_attendu" "$code" "$sortie"
        echec=1
    fi
}

verifier_cas "Restauration OK" "journaux/restaurations-ok.tsv" "GO" 0
verifier_cas "Restauration absente" "journaux/restaurations-absentes.tsv" "STOP" 1
verifier_cas "Restauration en echec" "journaux/restaurations-echec.tsv" "STOP" 1

exit "$echec"