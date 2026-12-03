#!/bin/bash

toolbox=".sh-toolbox"
archives="$toolbox/archives"

if [ ! -d "$toolbox" ]; then
    echo "erreur, le dossier .sh-toolbox est introuvable"
    exit 1
fi

if [ ! -f "$archives" ]; then
    echo "erreur, le fichier archives est introuvable"
    exit 2
fi

i=0
while read ligne
do
    i=$((i+1))

    if [ "$i" -eq 1 ]; then
        i=$i
    else
        #on extrait le nom du fichier, la date et la cle
        nom=$(echo "$ligne" | cut -d':' -f1)
        date=$(echo "$ligne" | cut -d':' -f2)
        cle=$(echo "$ligne" | cut -d':' -f3)

        if [ -z "$cle" ]; then
            echo "nom archive : $nom, date : $date, clé : non connue"
        else
            echo "nom archive : $nom, date : $date, clé : $cle"
        fi

    

        if [ ! -f "$toolbox/$nom" ]; then
            echo "erreur, $nom est mentionnée mais introuvable"
            exit 3
        fi
    fi
done < "$archives"

for f in "$toolbox"/*.tar.gz
do
    base=$(basename "$f")
    ligne=$(grep "^$base:" "$archives")

    if [ -z "$ligne" ]; then
        echo "erreur, $base n’est pas déclaré dans archives"
    fi
done

exit 0
