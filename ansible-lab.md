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

### Create open ansible inventory

```
nano inventory.ini
```

### paste this inside

```
[lab]
localhost ansible_connection=local
```

---

### Set requirements/package of ansible to run

```
collections:
    - name: community.docker
     version: ">=3.8.0"
    - name: community.general
    - name: ansible.posix
```

- **Note:** ctrl + O then ctrl + x to save

---

### setting up for execution for three container execution

```
nano group_vars/all.yml
```

### paste this

```
project_root: "{{ inventory_dir }}"
images_dir: "{{ project_root }}/images"
build_dir: "{{ project_root }}/build"

lab_user: "{{ lookup('env', 'SUDO_USER') or lookup('env', 'USER') }}"

timezone: Asia/Manila

web_src: /mnt/c/Users/Fenrilis/Documents/GitHub/CLOUDPLUS/web
web_files:
  - sample.html
  - login.html
web_index: sample.html
web_root: /var/www/cloudplus
```

- **Note:** change lab_m to the prev. m value, CHANGE THE FIRST LINE ONLY (lab_m: 67)

```

lab_m: 67
docker_network:
  name: cloudplus_net
  subnet: "10.{{ lab_m }}.1.0/24"
  gateway: "10.{{ lab_m }}.1.1"
docker_dns:
  - 1.1.1.1
  - 8.8.8.8

distros:
  - name: ubuntu
    container: web-ubuntu
    ip: "10.{{ lab_m }}.1.210"
    host_port: 8081
    pkg: apt
    nginx_user: www-data
    rootfs_url: https://cloud-images.ubuntu.com/wsl/releases/24.04/current/ubuntu-noble-wsl-amd64-24.04lts.rootfs.tar.gz

  - name: mint
    container: web-mint
    ip: "10.{{ lab_m }}.1.230"
    host_port: 8082
    pkg: apt
    nginx_user: www-data
    rootfs_url: ""
    export_from: linuxmintd/mint22.3-amd64:latest

  - name: rocky
    container: web-rocky
    ip: "10.{{ lab_m }}.1.220"
    host_port: 8083
    pkg: dnf
    nginx_user: nginx
    rootfs_url: https://dl.rockylinux.org/pub/rocky/9/images/x86_64/Rocky-9-WSL-Base.latest.x86_64.wsl
```

---

### using jenkins for ansible to generate 3 docker containers

```
nano templates/Dockerfile.j2
```

### paste this

```
FROM cloudplus/{{ item.name }}-base:latest

ENV container=docker
{% if item.pkg == 'apt' %}
ENV DEBIAN_FRONTEND=noninteractive
RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d && chmod +x /usr/sbin/policy-rc.d \
 && apt-get update \
 && apt-get install -y --no-install-recommends nginx ca-certificates \
 && rm -rf /var/lib/apt/lists/*
{% else %}
RUN dnf -y install nginx \
 && dnf clean all
{% endif %}

RUN mkdir -p {{ web_root }}
EXPOSE 80
STOPSIGNAL SIGQUIT
CMD ["nginx", "-g", "daemon off;"]
```

---
