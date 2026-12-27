# Ferrite – Proxmox VE Helper Script

LXC-Installer für [Ferrite](https://github.com/koroblabs/ferrite-server) (selbst gehosteter
DNS-Filter in Rust) im Stil der [community-scripts](https://community-scripts.github.io/ProxmoxVE/).
Nutzt deren Engine (`community-scripts/core`) für Dialoge, Container-Erstellung und `update`-Befehl.

- Debian 13, unprivilegiert, 1 vCPU / 512 MB RAM / 4 GB Disk
- Native Installation ohne Docker (offizieller `install.sh` von Ferrite, prüft SHA256)
- amd64 und arm64

## Installation

Auf dem Proxmox-Host (Shell als root):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/darkofshadwo/proxmox-ferrite/main/ct/ferrite.sh)"
```

Alternativ lokal:

```bash
git clone https://github.com/darkofshadwo/proxmox-ferrite /root/proxmox-ferrite
bash /root/proxmox-ferrite/ct/ferrite.sh
```

## Nach der Installation

1. **Zuerst Passwort setzen** – ohne Passwort ist das Panel im LAN offen:
   ```bash
   pct exec <CTID> -- ferrite passwd
   ```
2. Optional lokale Netz-Zonen erkennen: `pct exec <CTID> -- ferrite setup`
3. Web-UI: `http://<CT-IP>` (bzw. `http://fe.te`, sobald Ferrite dein DNS ist)
4. DNS des Routers/der Geräte auf `<CT-IP>` setzen

- Konfiguration: `/etc/ferrite/config.toml`, Daten: `/var/lib/ferrite`
- Updates: im Web-UI **oder** im Container `update` ausführen
- WireGuard-Tunnel laufen im Userspace-Modus. Für den schnelleren Kernel-Modus auf dem
  Proxmox-Host `modprobe wireguard` laden (dauerhaft: `echo wireguard >/etc/modules-load.d/wireguard.conf`).
