#!/bin/bash

# Vérifie si zenity est installé
if ! command -v zenity &> /dev/null; then
    echo "Zenity n'est pas installé. Installez-le avec : sudo apt install zenity"
    exit 1
fi

# 1. Message explicite pour choisir le dossier SOURCE
zenity --info \
  --title="Dossier source" \
  --text="Cliquer sur valider"

SOURCE_DIR=$(zenity --file-selection --directory --title="Sélectionnez le dossier SOURCE")
[ -z "$SOURCE_DIR" ] && exit

# 2. Message explicite pour choisir le dossier DESTINATION
zenity --info \
  --title="Dossier destination" \
  --text= "Cliquer sur valider"

DEST_DIR=$(zenity --file-selection --directory --title="Sélectionnez le dossier DESTINATION")
[ -z "$DEST_DIR" ] && exit

LOG_FILE="$DEST_DIR/log.txt"

# Sous-dossiers
DOC_DIR="$DEST_DIR/docs"
VID_DIR="$DEST_DIR/videos"
AUD_DIR="$DEST_DIR/audio"
IMG_DIR="$DEST_DIR/images"
TXT_DIR="$DEST_DIR/texte"

mkdir -p "$DOC_DIR" "$VID_DIR" "$AUD_DIR" "$IMG_DIR" "$TXT_DIR"
> "$LOG_FILE"

# Définir les groupes d'extensions
doc_ext="pdf doc docx xls xlsx ppt pptx"
vid_ext="mp4 avi mkv mov mpg"
aud_ext="mp3 wav"
img_ext="png jpg jpeg bmp gif"
txt_ext="txt gz"

(
  # Traitement dans une sous-coquille
  find "$SOURCE_DIR" -type f | while read -r file; do
    ext="${file##*.}"
    ext_lc=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    base_name=$(basename "$file")

    # Identifier le dossier cible
    if [[ " $doc_ext " =~ " $ext_lc " ]]; then
        dest_dir="$DOC_DIR"; tag="DOC"
    elif [[ " $vid_ext " =~ " $ext_lc " ]]; then
        dest_dir="$VID_DIR"; tag="VIDEO"
    elif [[ " $aud_ext " =~ " $ext_lc " ]]; then
        dest_dir="$AUD_DIR"; tag="AUDIO"
    elif [[ " $img_ext " =~ " $ext_lc " ]]; then
        dest_dir="$IMG_DIR"; tag="IMAGE"
    elif [[ " $txt_ext " =~ " $ext_lc " ]]; then
        dest_dir="$TXT_DIR"; tag="TEXTE"
    else
        echo "[IGNORÉ]   $file" >> "$LOG_FILE"
        continue
    fi

    dest_path="$dest_dir/$base_name"

    if [[ -e "$dest_path" ]]; then
        echo "[DUPLICATA] $file existe déjà dans $dest_dir" >> "$LOG_FILE"
    else
        cp "$file" "$dest_path"
        echo "[$tag]      $file" >> "$LOG_FILE"
    fi
  done
) |
zenity --progress \
  --title="Traitement en cours" \
  --text="🔄 Le tri des fichiers est en cours...\nCela peut prendre un moment selon la quantité de fichiers." \
  --pulsate \
  --auto-close \
  --width=400

# Traitement des fichiers
find "$SOURCE_DIR" -type f | while read -r file; do
    ext="${file##*.}"
    ext_lc=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    base_name=$(basename "$file")

    # Déterminer la destination en fonction de l'extension
    if [[ " $doc_ext " =~ " $ext_lc " ]]; then
        dest_dir="$DOC_DIR"
        tag="DOC"
    elif [[ " $vid_ext " =~ " $ext_lc " ]]; then
        dest_dir="$VID_DIR"
        tag="VIDEO"
    elif [[ " $aud_ext " =~ " $ext_lc " ]]; then
        dest_dir="$AUD_DIR"
        tag="AUDIO"
    elif [[ " $img_ext " =~ " $ext_lc " ]]; then
        dest_dir="$IMG_DIR"
        tag="IMAGE"
    elif [[ " $txt_ext " =~ " $ext_lc " ]]; then
        dest_dir="$TXT_DIR"
        tag="TEXTE"
    else
        echo "[IGNORÉ]   $file" >> "$LOG_FILE"
        continue
    fi

    dest_path="$dest_dir/$base_name"

    if [[ -e "$dest_path" ]]; then
        echo "[DUPLICATA] $file existe déjà dans $dest_dir" >> "$LOG_FILE"
    else
        cp "$file" "$dest_path"
        echo "[$tag]      $file" >> "$LOG_FILE"
    fi
done

zenity --info --title="Tri terminé" --text="✅ Le tri est terminé avec succès.\n📄 Log disponible : $LOG_FILE"
