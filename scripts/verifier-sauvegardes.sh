#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -r "$SCRIPT_DIR/rapport-sauvegardes.sh" ]]; then
    # shellcheck source=scripts/rapport-sauvegardes.sh
    source "$SCRIPT_DIR/rapport-sauvegardes.sh"
fi

if [[ $# -lt 3 || $# -gt 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [JOURNAL_RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
journal_restaurations=${4:-}

if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi

if [[ -n "$journal_restaurations" && ! -r "$journal_restaurations" ]]; then
    printf 'Journal des restaurations illisible.\n' >&2
    exit 2
fi

sortie_awk=$(awk -F '\t' -v environnement="$environnement" -v has_resto="${journal_restaurations:+1}" '
    FNR == 1 {
        fichier_num++
    }

    fichier_num == 1 {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    fichier_num == 2 && $3 in attendu && $2 == environnement {
        if (!($3 in heure) || $1 >= heure[$3]) {
            heure[$3] = $1
            statut[$3] = $4
            id_sauvegarde[$3] = $5
        }
        next
    }

    fichier_num == 3 && $2 == environnement && $3 == "inscriptions" {
        if (!($4 in heure_resto) || $1 >= heure_resto[$4]) {
            heure_resto[$4] = $1
            statut_resto[$4] = $5
        }
        next
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        succes = 0
        preuve_id = "AUCUN"
        raison = "Sauvegardes valides"

        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    if (service == "inscriptions") {
                        id = id_sauvegarde[service]
                        if (has_resto != "1") {
                            printf "inscriptions : restauration NON VERIFIEE (journal manquant pour %s)\n", id
                            raison = sprintf("Preuve manquante en %s pour %s (journal des restaurations non fourni)", environnement, id)
                        } else if (!(id in statut_resto)) {
                            printf "inscriptions : restauration ABSENTE pour %s\n", id
                            raison = sprintf("Preuve manquante en %s pour %s (aucun essai valide dans cet environnement)", environnement, id)
                        } else if (statut_resto[id] != "OK") {
                            printf "inscriptions : restauration %s pour %s (%s)\n", statut_resto[id], id, heure_resto[id]
                            raison = sprintf("Preuve manquante en %s pour %s (statut %s a %s)", environnement, id, statut_resto[id], heure_resto[id])
                        } else {
                            printf "inscriptions : restauration OK pour %s (%s)\n", id, heure_resto[id]
                            preuve_id = id
                            raison = sprintf("Preuve retenue en %s pour %s (OK a %s)", environnement, id, heure_resto[id])
                            succes++
                        }
                    } else {
                        succes++
                    }
                } else {
                    raison = sprintf("Sauvegarde %s en echec pour %s", statut[service], service)
                }
            } else {
                printf "%s : ABSENT\n", service
                raison = sprintf("Service %s absent du journal de sauvegarde en %s", service, environnement)
            }
        }

        verdict = (succes == nombre ? "GO" : "STOP")
        printf "%s : %d/%d sauvegardes OK (%s)\n", verdict, succes, nombre, environnement
        printf "META\t%s\t%s\t%s\t%s\n", verdict, environnement, preuve_id, raison
        exit (succes == nombre ? 0 : 1)
    }
' "$inventaire" "$journal" ${journal_restaurations:+"$journal_restaurations"})
code_retour=$?

if [[ $code_retour -eq 2 ]]; then
    exit 2
fi

ligne_meta=$(printf '%s\n' "$sortie_awk" | grep '^META	')
printf '%s\n' "$sortie_awk" | grep -v '^META	'

IFS=$'\t' read -r _ verdict env_retenu id_retenu raison_retenue <<< "$ligne_meta"

if declare -F afficher_rapport_decision >/dev/null; then
    afficher_rapport_decision "$verdict" "$env_retenu" "$id_retenu" "$raison_retenue"
else
    printf 'Decision [%s] (%s) | Preuve : %s | %s\n' "$verdict" "$env_retenu" "$id_retenu" "$raison_retenue"
fi

exit "$code_retour"