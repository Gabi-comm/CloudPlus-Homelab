# ANSIBLE LAB

---

## Step 1 – Prepare the environment

---

### In CMD

---

```
wsl --list --verbose
wsl --install -d Ubuntu-24.04
```

---

### If WSL is freshly download

```
account: administrator
password: C1sc0123
exit
```

---

### setup as default (WSL2)

---

```
wsl --set-default-version 2
wsl --set-default Ubuntu-24.04
```

---

### access the WSL2 linux

---

```
wsl -d Ubuntu-24.04
```

---

### for automatic start docker inside the WSL linux

```
sudo nano /etc/wsl.conf
[boot]
systemd=true

[network]
generateResolvConf=true
```

---

### restart linux

```
exit
wsl --shutdown
wsl -d Ubuntu-24.04
```

---

### updating ubuntu feature

```
sudo apt update
sudo apt upgrade
curl -I https://download.docker.com
sudo sed -i 's/generateResolvConf=true/generateResolvConf=false/' /etc/wsl.conf
sudo rm -f /etc/resolv.conf
printf 'nameserver 1.1.1.1\nnameserver 8.8.8.8\n' | sudo tee /etc/resolv.conf
```

---

### Restart linux

```
exit
wsl --shutdown
wsl -d Ubuntu-24.04
```

---

### Check the mount repo inside WSL

#### WSL-UBUNTU

```
ls /mnt/c/Users/Administrator/Documents/Github/CLOUDPLUS/web
C:\Users\Administrator\Documents\Github\CloudPlus-Homelab
```

- **Note:** make sure that the cloudplus is in the right directory if not plss change

---

## Step 2 - Ansible Setup

- **Note:** m = any number u want also that its all consistent (e.g. 23 laht ng m)
  | Container | Linux | Container IP | From Windows |
  |---|---|---|---|
  | web-ubuntu | Ubuntu 24.04 | `10.m.1.210` | `http://localhost:8081` |
  | web-rocky | Rocky Linux 9 | `10.m.1.220` | `http://localhost:8083` |
  | web-mint | Linux Mint 22.3 | `10.m.1.230` | `http://localhost:8082` |

---

### Update the ubuntu again then download the py docker and py yaml

```
sudo apt update
sudo apt install -y ansible python3-docker python3-yaml nano
```

### Check ansible

```
ansible --version
```

---

## Step 3 - Building Ansible & Playbook

### WSL-Ubuntu

```
cd..
cd..
```

- **Note:** must be in "/mnt/c#" directory

```
mkdir -p ~/cloudplus-ansible/{group_vars,templates,playbook1}
cd ~/cloudplus-ansible
```

---

### Change the Ansible Conf

```
nano ansible.cfg
```

---

### paste this inside

```
[defaults]
inventory = inventory.ini
host_key_checking = False
retry_files_enabled = False
interpreter_python = /usr/bin/python3
callback_result_format = yaml
deprecation_warnings = False

[privilege_escalation]
become = True
become_method = sudo
```

- **Note:** ctrl + O then ctrl + x to save

---
