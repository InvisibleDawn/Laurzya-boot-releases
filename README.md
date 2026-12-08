# Laurzya Boot

Créateur de clé USB multiboot de la gamme [Laurzya](https://laurzya.com) : une seule clé pour démarrer
Debian, Fedora, Linux Mint, Ubuntu MATE, CachyOS, GParted… ou tes propres ISO. Debian, Fedora et Windows.

Dernière version : **1.2.0** (français, anglais, espagnol ; Windows 10 / 11 : version 1.1.0). L'application se met ensuite à jour toute seule.

**Debian / Laurzya Linux**
```
wget https://raw.githubusercontent.com/InvisibleDawn/Laurzya-boot-releases/main/laurzya-boot_latest_amd64.deb
sudo apt install ./laurzya-boot_latest_amd64.deb
```

**Windows 10 / 11** : [laurzya-boot_latest_x64-setup.exe](https://raw.githubusercontent.com/InvisibleDawn/Laurzya-boot-releases/main/laurzya-boot_latest_x64-setup.exe)
(installateur non signé : SmartScreen > Informations complémentaires > Exécuter quand même).

**Fedora**
```
wget https://raw.githubusercontent.com/InvisibleDawn/Laurzya-boot-releases/main/laurzya-boot-latest.x86_64.rpm
sudo dnf install ./laurzya-boot-latest.x86_64.rpm
```

Moteur de démarrage : Ventoy (GPL v3), téléchargé par l'application depuis son dépôt officiel. © 2026 Laurzya.
