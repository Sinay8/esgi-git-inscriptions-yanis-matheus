#!/usr/bin/env bash
set -u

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

awk -F '\t' -v environnement="$environnement" -v has_resto="${journal_restaurations:+1}" '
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
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    if (service == "inscriptions") {
                        id = id_sauvegarde[service]
                        if (has_resto != "1") {
                            printf "inscriptions : restauration NON VERIFIEE (journal manquant pour %s)\n", id
                        } else if (!(id in statut_resto)) {
                            printf "inscriptions : restauration ABSENTE pour %s\n", id
                        } else if (statut_resto[id] != "OK") {
                            printf "inscriptions : restauration %s pour %s (%s)\n", statut_resto[id], id, heure_resto[id]
                        } else {
                            printf "inscriptions : restauration OK pour %s (%s)\n", id, heure_resto[id]
                            succes++
                        }
                    } else {
                        succes++
                    }
                }
            } else {
                printf "%s : ABSENT\n", service
            }
        }
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            succes == nombre ? "GO" : "STOP", succes, nombre, environnement
        exit (succes == nombre ? 0 : 1)
    }
' "$inventaire" "$journal" ${journal_restaurations:+"$journal_restaurations"}