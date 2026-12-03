#!/bin/bash

toolbox=".sh-toolbox"
archives="$toolbox/archives"


#dossier absent
if [ ! -d "$toolbox" ]; then
     echo "le dossier .sh-toolbox est absent"
     echo "le creer ? (oui/non)"
     read choix
     if [ "$choix" = "oui" ]; then
         mkdir "$toolbox"
         echo "dossier cree"
     else
         echo "arret"
         exit 1
     fi
fi

#fichier archives absent
if [ ! -f "$archives" ]; then
     echo "le fichier archives est absent"
     echo "le creer ? (oui/non)"
     read choix
     if [ "$choix" = "oui" ]; then
         echo "0" > "$archives"
         echo "fichier cree"
     else
         echo "arret"
         exit 2
     fi
fi

#copie des lignes sans la premiere dans un fichier temporaire
temp_arch="$toolbox/temp_arch"
tail -n +2 "$archives" > "$temp_arch"

#archives declarees mais absentes du dossier
while read ligne
do
     nom=$(echo "$ligne" | cut -d':' -f1)

     if [ -n "$nom" ]; then
         if [ ! -f "$toolbox/$nom" ]; then
             echo "$nom apparait dans le fichier archives mais le  
fichier est absent de .sh-toolbox"
             echo "supprimer cette ligne dans archives ? (oui/non)"
             read choix

             if [ "$choix" = "oui" ]; then
                 tmp="$archives.tmp"
                 > "$tmp"
                 while read l2
                 do
                     debut=$(echo "$l2" | cut -d':' -f1)
                     if [ "$debut" != "$nom" ]; then
                         echo "$l2" >> "$tmp"
                     fi
                 done < "$archives"
                 mv "$tmp" "$archives"
                 echo "ligne supprimee"
             fi
         fi
     fi
done < "$temp_arch"

rm "$temp_arch"

#fichiers presents dans .sh-toolbox mais non declares dans archives
liste2=$(ls "$toolbox"/*.tar.gz 2>/dev/null)

if [ -n "$liste2" ]; then
     for fich in $liste2
     do
         base=$(basename "$fich")

         ligne=$(grep "^$base:" "$archives")

         if [ -z "$ligne" ]; then
             echo "$base est present dans .sh-toolbox mais pas dans le  
fichier archives"
             echo "ajouter (a), supprimer (s), ignorer (n)"
             read choix

             if [ "$choix" = "a" ]; then
                 date=$(date +"%Y%m%d-%H%M%S")
                 echo "$base:$date:" >> "$archives"
                 echo "ajoute"
             elif [ "$choix" = "s" ]; then
                 rm "$fich"
                 echo "supprime"
             else
                 echo "ignore"
             fi
         fi
     done
fi

#mise a jour du compteur en premiere ligne
nb2=$(tail -n +2 "$archives" | wc -l)
echo "$nb2" > "$archives.tmp"
tail -n +2 "$archives" >> "$archives.tmp"
mv "$archives.tmp" "$archives"

echo "restauration terminee"
exit 0



