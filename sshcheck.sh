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
