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

# Functie care citeste valoarea unei optiuni din fisier
citeste() {
    # tail -1 = ia ultima linie gasita (intr-un fisier de configuratie ssh daca o configuratie apare de mai multe ori, ultima valoare este luata in considerare)
    grep -i "^$1" "$FISIERCONFIG" | tail -1 | awk '{print $2}'
}

# Verific PermitRootLogin
VALOARE=$(citeste "PermitRootLogin")
if [ -z "$VALOARE" ]; then
    echo "AVERTISMENT: PermitRootLogin nu este setat. Valoarea implicita poate fi nesigura pentru securitate."
elif [ "$VALOARE" = "no" ]; then
    echo "OK: PermitRootLogin este setat la 'no'."
else
    echo "PROBLEMA: PermitRootLogin este setat la '$VALOARE'. Recomandat este: 'no'"
fi

# Verific PasswordAuthentication
VALOARE=$(citeste "PasswordAuthentication")
if [ -z "$VALOARE" ]; then
    echo "AVERTISMENT: PasswordAuthentication nu este setat. Recomandat este: 'no' si implicit folosirea cheilor ssh."
elif [ "$VALOARE" = "no" ]; then
    echo "OK: PasswordAuthentication este setat la 'no'."
else
    echo "PROBLEMA: PasswordAuthentication este setat la '$VALOARE'. Recomandat este: 'no'."
fi

# Verific PermitEmptyPasswords
VALOARE=$(citeste "PermitEmptyPasswords")
if [ -z "$VALOARE" ]; then
    echo "OK: PermitEmptyPasswords nu este setat (Este implicit setat la 'no')."
elif [ "$VALOARE" = "no" ]; then
    echo "OK: PermitEmptyPasswords este setat la 'no'."
else
    echo "PROBLEMA: PermitEmptyPasswords este setat la '$VALOARE'. Recomandat este: 'no'."
fi

# Verific X11Forwarding
VALOARE=$(citeste "X11Forwarding")
if [ -z "$VALOARE" ]; then
    echo "OK: X11Forwarding nu este setat (Este implicit setat 'no')."
elif [ "$VALOARE" = "no" ]; then
    echo "OK: X11Forwarding este setat 'no'."
else
    echo "AVERTISMENT: X11Forwarding este setat '$VALOARE'. Recomandat este: 'no' daca nu ai nevoie de interfata grafica."
fi

# Verific MaxAuthTries
VALOARE=$(citeste "MaxAuthTries")
if [ -z "$VALOARE" ]; then
    echo "AVERTISMENT: MaxAuthTries nu este setat. Recomandat este: intre 3 si 6."
elif [ "$VALOARE" -le 6 ] 2>/dev/null; then
    echo "OK: MaxAuthTries este setat la '$VALOARE'."
else
    echo "PROBLEMA: MaxAuthTries este setat la '$VALOARE'. Recomandat este: maxim 6."
fi

# Lista de optiuni importante de verificat pentru duplicate
OPTIUNI="PermitRootLogin PasswordAuthentication PermitEmptyPasswords X11Forwarding MaxAuthTries Port Protocol UsePAM"
for optiune in $OPTIUNI; do
    # Numar de cate ori apare optiunea (nu luam in considerare comentariile)
    NUMAR=$(grep -i "^$optiune" "$FISIERCONFIG" | wc -l)
    if [ "$NUMAR" -gt 1 ]; then
        echo "PROBLEMA: '$optiune' apare de $NUMAR ori. Doar ultima valoare va fi folosita."
        grep -ni "^$optiune" "$FISIERCONFIG" | while read linie; do
            echo "Linia $linie."
        done
        echo "Valoare activa: $(citeste "$optiune")"
    fi
done

# Verific daca au fost gasite duplicate
TOTALDUPLICATE=0
for optiune in $OPTIUNI; do
    NUMAR=$(grep -i "^$optiune" "$FISIERCONFIG" | wc -l)
    if [ "$NUMAR" -gt 1 ]; then
        TOTALDUPLICATE=$((TOTALDUPLICATE + 1))
    fi
done

if [ "$TOTALDUPLICATE" -eq 0 ]; then
    echo "OK: Nu au fost gasite optiuni duplicate."
fi
