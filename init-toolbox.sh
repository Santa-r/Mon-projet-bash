#!/bin/bash

toolbox=".sh-toolbox"
archives="$toolbox/archives"

#creation du dossier si il n existe pas
if [ ! -d "$toolbox" ]; then
    echo "creation du dossier $toolbox"
    mkdir "$toolbox"
    if [ $? -ne 0 ]; then
        echo "probleme creation dossier"
        exit 1
    fi

    echo "0" > "$archives"
    if [ $? -ne 0 ]; then
        echo "probleme creation archives"
        exit 1
    fi

    exit 0
fi

#fichier archives absent 
if [ ! -f "$archives" ]; then
    echo "creation du fichier archives"
    echo "0" > "$archives"
    if [ $? -ne 0 ]; then
        echo "erreur ecriture archives"
        exit 1
    fi
fi

#verifier qu il n y a rien d autre dans le dossier
for x in "$toolbox"/*;do
    if [ "$x" != "$archives" ]; then
        echo "erreur, .sh-toolbox contient autres fichiers/dossiers que archives"
        exit 2
    fi
done

exit 0
