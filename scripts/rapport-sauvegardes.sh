#!/usr/bin/env bash

afficher_rapport_decision() {
    local verdict="$1"
    local environnement="$2"
    local identifiant="$3"
    local raison="$4"

    printf 'Verdict : %s\n' "$verdict"
    printf 'Environnement : %s\n' "$environnement"
    printf 'Identifiant : %s\n' "$identifiant"
    if [ "$verdict" = "GO" ]; then
        printf 'Preuve retenue : %s (%s) - %s\n' "$identifiant" "$environnement" "$raison"
    else
        printf 'Preuve manquante : %s (%s) - %s\n' "$identifiant" "$environnement" "$raison"
    fi
}

if [ "${BASH_SOURCE[0]}" = "$0" ] && [ "$#" -ge 4 ]; then
    afficher_rapport_decision "$1" "$2" "$3" "$4"
fi