#!/bin/bash
# Verificator de configuratie SSH - Samoila Rares (134)

FISIERCONFIG="$1"
# Verific daca am primit argumentul
if [ $# -eq 0 ]; then
    echo "Mod de utilizare: $0 FISIERCONFIG (spre ex: $0 /etc/ssh/sshd_config)"
    exit 1
fi

# Verific daca exista fisierul primit ca si argument
if [ ! -e "$FISIERCONFIG" ]; then
    echo "EROARE: Fisierul '$FISIERCONFIG' nu exista."
    exit 1
fi

# Verific daca fisierul primit ca si argument este un fisier regular (nu director, nu shortcut catre alt fisier, etc.)
if [ ! -f "$FISIERCONFIG" ]; then
    echo "EROARE: Fisierul '$FISIERCONFIG' nu este un fisier regular."
    exit 1
fi

# Verific daca userul care ruleaza scriptul are permisiune sa citeasca fisierul dat ca argument
if [ ! -r "$FISIERCONFIG" ]; then
    echo "EROARE: Userul $(whoami) nu are permisiuni de citire pentru '$FISIERCONFIG'."
    exit 1
fi

echo "OK: Fisierul '$FISIERCONFIG' exista si poate fi citit."

PERMISIUNIFISIER=$(stat -c "%a" "$FISIERCONFIG")
# Verific permisiunile pentru fisier
if [ "$PERMISIUNIFISIER" = "600" ]; then
    echo "OK: Permisiunile fisierului sunt '$PERMISIUNIFISIER' (doar root poate sa scrie si sa citeasca)."
elif [ "$PERMISIUNIFISIER" = "644" ]; then
    echo "AVERTISMENT: Permisiunile fisierului sunt '$PERMISIUNIFISIER'. Schimba la 600 pentru securitate maxima (chmod 600 $FISIERCONFIG)."
else
    echo "PROBLEMA: Permisiunile fisierului sunt '$PERMISIUNIFISIER'. Schimba la 600 pentru securitate maxima (chmod 600 $FISIERCONFIG)."
fi

PROPRIETARFISIER=$(stat -c "%U" "$FISIERCONFIG")
# Verific daca proprietarul fisierului este root
if [ "$PROPRIETARFISIER" = "root" ]; then
    echo "OK: Proprietarul fisierului este '$PROPRIETARFISIER'."
else
    echo "PROBLEMA: Proprietarul fisierului este '$PROPRIETARFISIER'. Schimba in root (chown root $FISIERCONFIG)."
fi
