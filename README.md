# ssh-config-checker

Script Bash care verifică configurația SSH a unui server, detectând setări nesigure și opțiuni duplicate din fișierul de configurație.

---

**Universitatea din București — Facultatea de Matematică și Informatică**

Disciplina: Instrumente și tehnici de bază în informatică (An 1, Sem 1)

Student: Samoilă Rareș

Laborant: Neagu Andrei Alexandru

---

## Utilizare

```bash
chmod +x ssh_checker.sh
sudo ./ssh_checker.sh /etc/ssh/sshd_config
```

## Ce verifică

- Existența și permisiunile fișierului de configurație (recomandat: `600`, proprietar: `root`)
- `PermitRootLogin` — recomandat `no`
- `PasswordAuthentication` — recomandat `no` (folosește chei SSH)
- `PermitEmptyPasswords` — recomandat `no`
- `X11Forwarding` — recomandat `no` dacă nu e nevoie de interfață grafică
- `MaxAuthTries` — recomandat maxim `6`
- Opțiuni duplicate (doar ultima valoare e luată în considerare de SSH)

## Tipuri de mesaje

| Mesaj | Semnificație |
|-------|--------------|
| `OK` (verde) | Setare corectă |
| `AVERTISMENT` (galben) | Setare suboptimală, dar nu critică |
| `PROBLEMA` (roșu) | Setare nesigură, necesită corecție |
| `EROARE` (roșu) | Problemă la citirea fișierului |

## Exemplu de output

```
OK: Fisierul '/etc/ssh/sshd_config' exista si poate fi citit.
OK: Permisiunile fisierului sunt '600'.
OK: Proprietarul fisierului este 'root'.
PROBLEMA: PermitRootLogin este setat la 'yes'. Recomandat este: 'no'
OK: PasswordAuthentication este setat la 'no'.
```
