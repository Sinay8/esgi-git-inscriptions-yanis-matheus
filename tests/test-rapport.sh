#!/usr/bin/env bash
set -u

source scripts/rapport-sauvegardes.sh
echec=0

out_go=$(afficher_rapport_decision "GO" "production" "INS-20261209-001" "Restauration validee en production")
if printf '%s\n' "$out_go" | grep -q "GO" && printf '%s\n' "$out_go" | grep -q "production" && printf '%s\n' "$out_go" | grep -q "INS-20261209-001"; then
    printf '[OK] Exemple GO : affichage valide\n'
else
    printf '[ECHEC] Exemple GO -> %s\n' "$out_go"
    echec=1
fi

out_stop=$(afficher_rapport_decision "STOP" "production" "INS-20261209-001" "Aucune restauration reussie en production")
if printf '%s\n' "$out_stop" | grep -q "STOP" && printf '%s\n' "$out_stop" | grep -q "production" && printf '%s\n' "$out_stop" | grep -q "INS-20261209-001"; then
    printf '[OK] Exemple STOP : affichage valide\n'
else
    printf '[ECHEC] Exemple STOP -> %s\n' "$out_stop"
    echec=1
fi

exit "$echec"