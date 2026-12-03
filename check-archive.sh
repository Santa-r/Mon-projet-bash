#!/bin/bash

toolbox=".sh-toolbox"
archives="$toolbox/archives"

#verifier .sh-toolbox
if [ ! -d "$toolbox" ]; then
    echo "erreur dossier manquant"
    exit 1
fi

#verifier fichier archives
if [ ! -f "$archives" ]; then
    echo "erreur fichier archives manquant"
    exit 2
fi

#afficher archives
echo "ARCHIVES DISPONIBLES :"
tail -n +2 "$archives" | cut -d':' -f1

echo "NOM DE L ARCHIVE A ANALYSER :"
read choix

#verifier archive
if [ ! -f "$toolbox/$choix" ]; then
    echo "erreur archive absente"
    exit 2
fi

#dossier temporaire
tmp="work_check"

if [ ! -d "$tmp" ]; then
    mkdir "$tmp"
fi

#extraction
tar -xzf "$toolbox/$choix" -C "$tmp"
if [ $? -ne 0 ]; then
    echo "erreur extraction"
    exit 3
fi

#auth.log
log="$tmp/var/log/auth.log"
if [ ! -f "$log" ]; then
    echo "erreur auth.log manquant"
    exit 4
fi

#derniere connexion admin
ligne=$(grep " for admin " "$log" | tail -n 1)

if [ -z "$ligne" ]; then
    echo "aucune connexion admin trouvee"
    exit 4
fi

echo "derniere connexion admin :"
echo "$ligne"

#nettoyer espaces
norm=$(echo "$ligne" | tr -s ' ')

#extraire date
mois_txt=$(echo "$norm" | cut -d' ' -f1)
jour=$(echo "$norm" | cut -d' ' -f2)
heure=$(echo "$norm" | cut -d' ' -f3)

#jour 2 chiffres
if [ ${#jour} -eq 1 ]; then
    jour="0$jour"
fi

#split heure
hh=$(echo "$heure" | cut -d':' -f1)
mm=$(echo "$heure" | cut -d':' -f2)
ss=$(echo "$heure" | cut -d':' -f3)

#mois
mois="01"
[ "$mois_txt" = "Jan" ] && mois="01"
[ "$mois_txt" = "Feb" ] && mois="02"
[ "$mois_txt" = "Mar" ] && mois="03"
[ "$mois_txt" = "Apr" ] && mois="04"
[ "$mois_txt" = "May" ] && mois="05"
[ "$mois_txt" = "Jun" ] && mois="06"
[ "$mois_txt" = "Jul" ] && mois="07"
[ "$mois_txt" = "Aug" ] && mois="08"
[ "$mois_txt" = "Sep" ] && mois="09"
[ "$mois_txt" = "Oct" ] && mois="10"
[ "$mois_txt" = "Nov" ] && mois="11"
[ "$mois_txt" = "Dec" ] && mois="12"

#date reference 2025
refdate="2025${mois}${jour}${hh}${mm}.${ss}"
ref="$tmp/ref_time"
touch -t "$refdate" "$ref"

#dossier data
datadir="$tmp/data"
if [ ! -d "$datadir" ]; then
    echo "erreur dossier data manquant"
    exit 5
fi

echo "FICHIERS MODIFIES :"

mod="$tmp/modifies.lst"
mod_infos="$tmp/mod_infos.lst"
> "$mod"
> "$mod_infos"

#lister fichiers modifies
for chemin in $(find "$datadir" -type f); do
    test_newer=$(find "$chemin" -newer "$ref")
    if [ -n "$test_newer" ]; then
        nom=${chemin##*/}
        taille=$(wc -c < "$chemin")
        echo "${chemin#*/data/}"
        echo "$chemin" >> "$mod"
        echo "$chemin:$nom:$taille" >> "$mod_infos"
    fi
done

nb_mod=$(wc -l < "$mod")
if [ "$nb_mod" -eq 0 ]; then
    echo "aucun fichier modifie"
    exit 0
fi

echo "FICHIERS NON MODIFIES MEME NOM ET MEME TAILLE :"

non_mod="$tmp/non_mod.lst"
find "$datadir" -type f ! -newer "$ref" > "$non_mod"

#comparaison entre fichiers modifies et non modifies
while IFS=':' read chemin_m nom_m taille_m; do
    while read autre; do
        nom_autre=${autre##*/}
        if [ "$nom_autre" = "$nom_m" ]; then
            taille_autre=$(wc -c < "$autre")
            if [ "$taille_autre" -eq "$taille_m" ]; then
                echo "${autre#*/data/}"
            fi
        fi
    done < "$non_mod"
done < "$mod_infos"

exit 0
