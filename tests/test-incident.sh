#!/usr/bin/env bash
set -u

echec=0

out_ticket=$(bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv 2>&1)
code_ticket=$?
if [ "$code_ticket" -eq 1 ] && printf '%s\n' "$out_ticket" | grep -q "STOP" && printf '%s\n' "$out_ticket" | grep -q "production" && printf '%s\n' "$out_ticket" | grep -q "INS-20261209-001"; then
    printf '[OK] Ticket -> STOP (code 1) avec environnement et identifiant\n'
else
    printf '[ECHEC] Ticket : attendu STOP (code 1), obtenu code %s -> %s\n' "$code_ticket" "$out_ticket"
    echec=1
fi

out_temoin=$(bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-temoin.tsv 2>&1)
code_temoin=$?
if [ "$code_temoin" -eq 0 ] && printf '%s\n' "$out_temoin" | grep -q "GO" && printf '%s\n' "$out_temoin" | grep -q "production" && printf '%s\n' "$out_temoin" | grep -q "INS-20261209-001"; then
    printf '[OK] Temoin -> GO (code 0) avec environnement et identifiant\n'
else
    printf '[ECHEC] Temoin : attendu GO (code 0), obtenu code %s -> %s\n' "$code_temoin" "$out_temoin"
    echec=1
fi

exit "$echec"