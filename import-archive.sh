#!/bin/bash

toolbox=".sh-toolbox"
archives="$toolbox/archives"

#verifier la presence du dossier
if [ ! -d "$toolbox" ]; then
    echo "le dossier .sh-toolbox est manquant"
    exit 1
fi

#option "-f" pour remplacer sans demander a l'utilisateur
force=0
if [ "$1" = "-f" ]; then
    force=1
    shift
fi

#verifier qu au moins une archive est donnee
if [ "$#" -lt 1 ]; then
    echo "aucun fichier a importer"
    exit 0
fi

#verifier la presence du fichier archives
if [ ! -f "$archives" ]; then
    echo "fichier archives introuvable"
    exit 4
fi

#traitement de chaque archive
for fich in "$@"; do

    if [ ! -f "$fich" ]; then
        echo "le fichier $fich n existe pas"
        exit 2
    fi

    nom=$(basename "$fich")
    dest="$toolbox/$nom"
    fait=0

    if [ ! -f "$dest" ]; then
        cp "$fich" "$dest"
        if [ $? -ne 0 ]; then
            echo "erreur copie"
            exit 3
        fi
        echo "import de $nom dans .sh-toolbox"
        fait=1
    else
        if [ "$force" -eq 1 ]; then
            cp "$fich" "$dest"
            if [ $? -ne 0 ]; then
                echo "erreur remplacement"
                exit 3
            fi
            echo "remplacement de $nom"
            fait=1
        else
            echo "$nom existe deja, remplacer ? (oui/non)"
            read choix
            if [ "$choix" = "oui" ]; then
                cp "$fich" "$dest"
                if [ $? -ne 0 ]; then
                    echo "erreur remplacement"
                    exit 3
                fi
                echo "remplacement de $nom"
                fait=1
            else
                echo "la copie a ete annulee"
            fi
        fi
    fi

    if [ "$fait" -eq 1 ]; then
        nb=$(head -n 1 "$archives")
        nb2=$((nb+1))
        date=$(date +"%Y%m%d-%H%M%S")

        echo "$nb2" > "$archives.tmp"
        tail -n +2 "$archives" >> "$archives.tmp"
        echo "$nom:$date:" >> "$archives.tmp"

        mv "$archives.tmp" "$archives"
    fi

done

exit 0
