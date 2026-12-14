# RIVAN CONSOLE VM – STUDENT SETUP (HOME LAB)

- **Note:** This VM is your own "cloud". It runs the Rivan Management Console (VPC, EC2, RDS, S3)
- **Note:** Do this once. After that, just power on the VM and open the console (Step 6).

| Item | Value |
|---|---|
| VM name | `Rivan-Console` |
| OS | Ubuntu Server 24.04 |
| Linux login | user `rivan` · password `C1sc0123` |
| CPU / RAM | 4 vCPU / 6 GB (you can lower it to 4 GB) |
| Disk | about 12 GB, can grow up to 30 GB |
| Network Adapter 1 | Bridged (optional, not needed for the labs) |
| Network Adapter 2 | NAT (**required**: internet + how your PC opens the console) |
| Console URL | `http://<VM-IP>` (shown on the VM screen) |
| Mail inbox (sign-up codes) | `http://<VM-IP>:8025` |

- **Note:** &lt;VM-IP&gt; = the NAT address of YOUR VM, e.g. 192.168.80.129. Every PC gets a different one.

---

## Step 1 – Check your PC

- you need:

| Requirement | Minimum | Better |
|---|---|---|
| Windows | 10 / 11, 64-bit | |
| RAM | 8 GB | 16 GB |
| Free disk | 40 GB | 60 GB (SSD) |
| CPU | Virtualization (VT-x / AMD-V) **enabled in BIOS** | |
| VMware | VMware Workstation Pro 17 (free for personal use) | |

- check if virtualization is on

### cmd

```bat
systeminfo | findstr /i "Virtualization Hyper-V"
```

- **Note:** "Virtualization Enabled In Firmware: Yes" = OK
- **Note:** "A hypervisor has been detected" = also OK (VMware runs on top of Hyper-V)
- **Note:** "No" = turn on Intel VT-x / AMD SVM in the BIOS first

---

## Step 2 – Extract the VM

- copy Rivan-Console.zip from your instructor (flash drive / Drive link)
- right click the zip -> Extract All... -> extract to:

```text
C:\Users\<you>\Documents\Virtual Machines\
```

- **Note:** extract it FIRST. Do not open the VM from inside the zip.
- **Note:** extracting takes a few minutes (about 12 GB)

- you should now have this folder:

### cmd

```bat
dir "%USERPROFILE%\Documents\Virtual Machines\Rivan-Console"
```

- must list: Rivan-Console.vmx, Rivan-Console-disk1.vmdk (about 11 GB)

---

## Step 3 – Open the VM in VMware

### VMWARE

```text
File -> Open... (Ctrl+O)
```

- browse to Documents\Virtual Machines\Rivan-Console
- select Rivan-Console.vmx -> Open

![VM in the VMware library](img/setup/01-vmware-library.png)

- **Note:** if VMware asks "This virtual machine might have been moved or copied" -> choose  I Copied It

---

## Step 4 – Check the VM settings

### VMWARE

- select Rivan-Console -> Edit virtual machine settings

| Hardware | Set to |
|---|---|
| Memory | 6 GB (PC with 8 GB RAM -> 4 GB) |
| Processors | 4 (PC with 4 cores -> 2) |
| Network Adapter | Bridged (leave it) |
| Network Adapter 2 | **NAT** (must be NAT) |
| CD/DVD | not connected (no ISO needed) |

- **Note:** don't add or remove network adapters. The VM expects exactly these two.
- → OK

---

## Step 5 – Power on and log in

### VMWARE

```text
Power on this virtual machine
```

- wait 2–4 minutes. The console starts by itself (Docker). The screen can stay black for a while, that's normal.

- the login screen shows YOUR console address:

![VM login screen with the console URL](img/setup/03-vm-login.png)

- write down the address after "Console URL:". This is your &lt;VM-IP&gt;.
- **Note:** if it says "Console URL: http://" with no number, wait 30 seconds and press Enter

- log in (click inside the VM first, Ctrl+Alt to release the mouse)

### RIVAN-VM

```text
rivan-console login: rivan
Password: C1sc0123
```

- **Note:** the password doesn't show while typing. That's normal.

- after login you see the same addresses again:

![Login banner](img/setup/04-vm-banner.png)

- check that everything is running

### RIVAN-VM

```bash
ip -br a
cd ~/Rivan-Management-Console
docker compose ps
```

- **Note:** ens37 = NAT = your &lt;VM-IP&gt;. ens33 (bridged) may have no address at home, that's OK.
- **Note:** all services must say "Up" (nginx, web, mailpit, shell-gateway, ec2/rds/eks agents)

![ip and docker compose ps](img/setup/05-vm-check.png)

- test the internet inside the VM

### RIVAN-VM

```bash
ping -c 3 google.com
```

---

## Step 6 – Open the Rivan Console on your PC

### BROWSER (on your Windows PC)

```text
http://<VM-IP>
```

![Rivan Console in the browser](img/setup/06-console-browser.png)

- **Note:** use http:// (not https://)
- **Note:** the console is EMPTY. You create your own account in homelab.md, Step 1.

- the mail inbox (sign-up codes go here)

```text
http://<VM-IP>:8025
```

![Mail inbox](img/setup/07-mailpit.png)

- log in to the VM with SecureCRT (easier than the VMware window: copy/paste works)

### SECURECRT

```text
Quick Connect (lightning icon)
```

| Field | Value |
|---|---|
| Protocol | SSH2 |
| Hostname | `<VM-IP>` |
| Port | `22` |
| Username | `rivan` |
| Authentication | Password |

- → Connect -> Accept & Save -> password C1sc0123
- **Note:** tick "Save session" so next time you just double-click it.
- **Note:** if your &lt;VM-IP&gt; changes, right click the session -> Properties -> change the Hostname.

---

## Step 7 – Every day: start / stop

- START

### VMWARE

```text
Power on -> wait 2–4 min -> open http://<VM-IP>
```

- STOP (always shut down properly, or the console data can break)

### RIVAN-VM

```bash
sudo poweroff
```

- **Note:** or VMware -> VM -> Power -> Suspend (fastest, keeps everything running)
- **Note:** never "Power Off" the VM while it is running a database (RDS)

- **Note:** your &lt;VM-IP&gt; can change when you restart your PC. Always read it from the VM screen.
- **Note:** the VM updates the console automatically at boot (service rivan-hostip)

---

## Step 8 – Update the console (when your instructor says so)

### RIVAN-VM

```bash
cd ~/Rivan-Management-Console
git pull
docker compose up -d --build
```

- **Note:** the first build after a big update can take 10–30 minutes. Keep the VM on.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| VMware: "Device/Credential Guard is not compatible" | Update VMware Workstation Pro to 17.5+, or turn off Memory Integrity: Windows Security -> Device security -> Core isolation -> Memory integrity Off, restart. |
| VMware: "Virtualized Intel VT-x/EPT is not supported" / "VT-x disabled" | Turn on virtualization in the BIOS (Step 1). |
| "Not enough physical memory" | VM settings -> Memory 4 GB. Close Chrome tabs and other apps. |
| VM screen shows no Console URL | Wait 30 s and press Enter. Still empty -> log in and run `ip -br a`. ens37 has no IP -> Step 4: Network Adapter 2 must be NAT. |
| ens37 still has no IP | VMware -> Edit -> Virtual Network Editor -> Change Settings -> Restore Defaults. Then in the VM: `sudo netplan apply` |
| Browser: "site can't be reached" | Wrong address: read it again from the VM screen. Use `http://`. Try `ping <VM-IP>` in cmd. |
| Browser: "too many redirects" | Old login cookie (after a console reset). Clear cookies for &lt;VM-IP&gt; or use Incognito. |
| Browser: 502 Bad Gateway | The console is still starting. Wait 1 minute and refresh. Still 502 -> in the VM: `cd ~/Rivan-Management-Console && docker compose up -d` |
| Some services not "Up" | `cd ~/Rivan-Management-Console && docker compose up -d` then `docker compose ps` again |
| EC2 Connect page shows the wrong IP | In the VM: `sudo systemctl restart rivan-hostip` then refresh the page |
| `git pull` / `ping google.com` fails | The VM has no internet: check that your PC has internet, Network Adapter 2 = NAT, then `sudo netplan apply` |
| Forgot your console password | Ask your instructor, or reset the console: `cd ~/Rivan-Management-Console && docker compose down -v && docker compose up -d` (deletes ALL console data) |
