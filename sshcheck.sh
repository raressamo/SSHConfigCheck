#!/bin/bash
# Verificator de configuratie SSH - Samoila Rares (134)

# Functii pentru mesaje colorate
ok() {
    echo -e "\033[0;32mOK:\033[0m $1"
}
avertisment() {
    echo -e "\033[1;33mAVERTISMENT:\033[0m $1"
}
problema() {
    echo -e "\033[0;31mPROBLEMA:\033[0m $1"
}
eroare() {
    echo -e "\033[0;31mEROARE:\033[0m $1"
}

FISIERCONFIG="$1"
# Verific daca am primit argumentul
if [ $# -eq 0 ]; then
    echo "Mod de utilizare: $0 FISIERCONFIG (spre ex: $0 /etc/ssh/sshd_config)"
    exit 1
fi

# Verific daca exista fisierul primit ca si argument
if [ ! -e "$FISIERCONFIG" ]; then
    eroare "Fisierul '$FISIERCONFIG' nu exista."
    exit 1
fi

# Verific daca fisierul primit ca si argument este un fisier regular (nu director, nu shortcut catre alt fisier, etc.)
if [ ! -f "$FISIERCONFIG" ]; then
    eroare "Fisierul '$FISIERCONFIG' nu este un fisier regular."
    exit 1
fi

# Verific daca userul care ruleaza scriptul are permisiune sa citeasca fisierul dat ca argument
if [ ! -r "$FISIERCONFIG" ]; then
    eroare "Userul $(whoami) nu are permisiuni de citire pentru '$FISIERCONFIG'."
    exit 1
fi

ok "Fisierul '$FISIERCONFIG' exista si poate fi citit."

PERMISIUNIFISIER=$(stat -c "%a" "$FISIERCONFIG")
# Verific permisiunile pentru fisier
if [ "$PERMISIUNIFISIER" = "600" ]; then
    ok "Permisiunile fisierului sunt '$PERMISIUNIFISIER' (doar root poate sa scrie si sa citeasca)."
elif [ "$PERMISIUNIFISIER" = "644" ]; then
    avertisment "Permisiunile fisierului sunt '$PERMISIUNIFISIER'. Schimba la 600 pentru securitate maxima (chmod 600 $FISIERCONFIG)."
else
    problema "Permisiunile fisierului sunt '$PERMISIUNIFISIER'. Schimba la 600 pentru securitate maxima (chmod 600 $FISIERCONFIG)."
fi

PROPRIETARFISIER=$(stat -c "%U" "$FISIERCONFIG")
# Verific daca proprietarul fisierului este root
if [ "$PROPRIETARFISIER" = "root" ]; then
    ok "Proprietarul fisierului este '$PROPRIETARFISIER'."
else
    problema "Proprietarul fisierului este '$PROPRIETARFISIER'. Schimba in root (chown root $FISIERCONFIG)."
fi

# Functie care citeste valoarea unei optiuni din fisier
citeste() {
    # tail -1 = ia ultima linie gasita (intr-un fisier de configuratie ssh daca o configuratie apare de mai multe ori, ultima valoare este luata in considerare)
    grep -i "^$1" "$FISIERCONFIG" | tail -1 | awk '{print $2}'
}

# Verific PermitRootLogin
VALOARE=$(citeste "PermitRootLogin")
if [ -z "$VALOARE" ]; then
    avertisment "PermitRootLogin nu este setat. Valoarea implicita poate fi nesigura pentru securitate."
elif [ "$VALOARE" = "no" ]; then
    ok "PermitRootLogin este setat la 'no'."
else
    problema "PermitRootLogin este setat la '$VALOARE'. Recomandat este: 'no'"
fi

# Verific PasswordAuthentication
VALOARE=$(citeste "PasswordAuthentication")
if [ -z "$VALOARE" ]; then
    avertisment "PasswordAuthentication nu este setat. Recomandat este: 'no' si implicit folosirea cheilor ssh."
elif [ "$VALOARE" = "no" ]; then
    ok "PasswordAuthentication este setat la 'no'."
else
    problema "PasswordAuthentication este setat la '$VALOARE'. Recomandat este: 'no'."
fi

# Verific PermitEmptyPasswords
VALOARE=$(citeste "PermitEmptyPasswords")
if [ -z "$VALOARE" ]; then
    ok "PermitEmptyPasswords nu este setat (Este implicit setat la 'no')."
elif [ "$VALOARE" = "no" ]; then
    ok "PermitEmptyPasswords este setat la 'no'."
else
    problema "PermitEmptyPasswords este setat la '$VALOARE'. Recomandat este: 'no'."
fi

# Verific X11Forwarding
VALOARE=$(citeste "X11Forwarding")
if [ -z "$VALOARE" ]; then
    ok "X11Forwarding nu este setat (Este implicit setat 'no')."
elif [ "$VALOARE" = "no" ]; then
    ok "X11Forwarding este setat 'no'."
else
    avertisment "X11Forwarding este setat '$VALOARE'. Recomandat este: 'no' daca nu ai nevoie de interfata grafica."
fi

# Verific MaxAuthTries
VALOARE=$(citeste "MaxAuthTries")
if [ -z "$VALOARE" ]; then
    avertisment "MaxAuthTries nu este setat. Recomandat este: intre 3 si 6."
elif [ "$VALOARE" -le 6 ] 2>/dev/null; then
    ok "MaxAuthTries este setat la '$VALOARE'."
else
    problema "MaxAuthTries este setat la '$VALOARE'. Recomandat este: maxim 6."
fi

# Lista de optiuni importante de verificat pentru duplicate
OPTIUNI="PermitRootLogin PasswordAuthentication PermitEmptyPasswords X11Forwarding MaxAuthTries Port Protocol UsePAM"
for optiune in $OPTIUNI; do
    # Numar de cate ori apare optiunea (nu luam in considerare comentariile)
    NUMAR=$(grep -i "^$optiune" "$FISIERCONFIG" | wc -l)
    if [ "$NUMAR" -gt 1 ]; then
        problema "'$optiune' apare de $NUMAR ori. Doar ultima valoare va fi folosita."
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
    ok "Nu au fost gasite optiuni duplicate."
fi
