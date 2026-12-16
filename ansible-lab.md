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

### using jinja to create conf file for nginx

```
nano templates/nginx.conf.j2
```

### paste this

```
user {{ item.nginx_user }};
worker_processes auto;
pid /run/nginx.pid;

events {
    worker_connections 512;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;
    sendfile      on;
    access_log    /var/log/nginx/access.log;
    error_log     /var/log/nginx/error.log;

    server {
        listen 80 default_server;
        server_name _;
        root  {{ web_root }};
        index {{ web_index }};

        location / {
            try_files $uri $uri/ =404;
        }

        add_header X-Served-By "{{ item.container }}" always;
    }
}
```

### setup playbook that checks your WSL2 environment, configures networking and DNS for Docker, creates your project folders, and downloads the Ubuntu and Rocky rootfs archives

```
nano playbook1/requirement.yml
```

### paste this

```
- name: "Step 1 - Requirements: network + Linux images"
  hosts: lab
  gather_facts: true

  tasks:
    - name: Make sure this is running inside WSL2
      ansible.builtin.assert:
        that: "'microsoft' in ansible_kernel | lower"
        fail_msg: "Kernel '{{ ansible_kernel }}' is not WSL2. Run this from your WSL2 Ubuntu (see wslinstall.md)."

    - name: Make sure the distro is Ubuntu/Debian (Docker install step uses apt)
      ansible.builtin.assert:
        that: ansible_os_family == "Debian"
        fail_msg: "Found {{ ansible_distribution }}. Use the Ubuntu WSL distro."

    - name: Check the web folder exists
      ansible.builtin.stat:
        path: "{{ web_src }}"
      register: web_dir

    - name: Fail early if the web folder is missing
      ansible.builtin.assert:
        that: web_dir.stat.isdir | default(false)
        fail_msg: "{{ web_src }} not found. Is C: mounted at /mnt/c and the CLOUDPLUS repo there?"

    - name: Check each web file exists
      ansible.builtin.stat:
        path: "{{ web_src }}/{{ item }}"
      loop: "{{ web_files }}"
      register: web_file_stats

    - name: Fail if a web file is missing
      ansible.builtin.assert:
        that: item.stat.exists
        fail_msg: "Missing {{ item.item }} in {{ web_src }}"
        quiet: true
      loop: "{{ web_file_stats.results }}"
      loop_control:
        label: "{{ item.item }}"

    - name: Install basic network tools
      ansible.builtin.apt:
        name: [ca-certificates, curl, iproute2, iptables, dnsutils]
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Check WSL2 has a default route (NAT to Windows)
      ansible.builtin.command: ip route show default
      register: default_route
      changed_when: false
      failed_when: default_route.stdout == ""

    - name: Check WSL2 can reach the internet
      ansible.builtin.uri:
        url: https://download.docker.com
        method: HEAD
        timeout: 15
      register: inet
      retries: 3
      delay: 5
      until: inet.status is defined and inet.status < 400

    - name: Enable IP forwarding so containers can reach the internet
      ansible.posix.sysctl:
        name: net.ipv4.ip_forward
        value: "1"
        sysctl_set: true
        state: present
        reload: true

    - name: Create /etc/docker
      ansible.builtin.file:
        path: /etc/docker
        state: directory
        mode: "0755"

    - name: Give Docker public DNS servers (WSL's own DNS often fails inside containers)
      ansible.builtin.copy:
        dest: /etc/docker/daemon.json
        mode: "0644"
        content: "{{ {'dns': docker_dns, 'iptables': true, 'ip-forward': true} | to_nice_json }}\n"

    - name: Create images and build folders
      ansible.builtin.file:
        path: "{{ item }}"
        state: directory
        owner: "{{ lab_user }}"
        mode: "0755"
      loop:
        - "{{ images_dir }}"
        - "{{ build_dir }}"

    - name: Download rootfs tarballs (skipped if already downloaded)
      ansible.builtin.get_url:
        url: "{{ item.rootfs_url }}"
        dest: "{{ images_dir }}/{{ item.name }}.tar.gz"
        owner: "{{ lab_user }}"
        mode: "0644"
        timeout: 600
      loop: "{{ distros | selectattr('rootfs_url') | list }}"
      loop_control:
        label: "{{ item.name }} <- {{ item.rootfs_url | basename }}"
      register: dl
      retries: 3
      delay: 10
      until: dl is succeeded

    - name: Summary
      ansible.builtin.debug:
        msg:
          - "Default route: {{ default_route.stdout }}"
          - "Internet: OK (HTTP {{ inet.status }})"
          - "Images in {{ images_dir }}: {{ distros | selectattr('rootfs_url') | map(attribute='name') | join(', ') }}"
          - "Mint is exported from {{ (distros | selectattr('name', 'eq', 'mint') | first).export_from }} in dockerlaunch.yml (needs Docker first)."
```

---

### playbook 1 installing yml

```
nano  playbook1/install.yml
```

---

### paste this

```
- name: "Step 2 - Install Docker Engine"
  hosts: lab
  gather_facts: true

  tasks:
    - name: Find where the current docker command comes from
      ansible.builtin.stat:
        path: /usr/bin/docker
        follow: false
      register: docker_bin

    - name: Stop if Docker Desktop's WSL integration owns the docker command
      ansible.builtin.assert:
        that: >-
          not (docker_bin.stat.islnk | default(false)) or
          'docker-desktop' not in (docker_bin.stat.lnk_source | default(''))
        fail_msg: >-
          /usr/bin/docker points to Docker Desktop ({{ docker_bin.stat.lnk_source | default('') }}).
          Turn off Docker Desktop > Settings > Resources > WSL integration for this distro,
          run 'wsl --shutdown' in cmd, reopen WSL and run again.

    - name: Remove old/conflicting Docker packages
      ansible.builtin.apt:
        name: [docker.io, docker-doc, docker-compose, podman-docker, containerd, runc]
        state: absent

    - name: Install prerequisites
      ansible.builtin.apt:
        name: [ca-certificates, curl, gnupg, python3-docker, python3-requests]
        state: present
        update_cache: true

    - name: Create the apt keyrings folder
      ansible.builtin.file:
        path: /etc/apt/keyrings
        state: directory
        mode: "0755"

    - name: Download Docker's GPG key
      ansible.builtin.get_url:
        url: https://download.docker.com/linux/ubuntu/gpg
        dest: /etc/apt/keyrings/docker.asc
        mode: "0644"

    - name: Add the Docker apt repository
      ansible.builtin.apt_repository:
        repo: >-
          deb [arch={{ 'amd64' if ansible_architecture == 'x86_64' else 'arm64' }}
          signed-by=/etc/apt/keyrings/docker.asc]
          https://download.docker.com/linux/ubuntu {{ ansible_distribution_release }} stable
        filename: docker
        state: present

    - name: Install Docker Engine, CLI, containerd, buildx and compose
      ansible.builtin.apt:
        name:
          - docker-ce
          - docker-ce-cli
          - containerd.io
          - docker-buildx-plugin
          - docker-compose-plugin
        state: present
        update_cache: true

    - name: Add {{ lab_user }} to the docker group (takes effect on next WSL login)
      ansible.builtin.user:
        name: "{{ lab_user }}"
        groups: docker
        append: true

    - name: Start + enable Docker (systemd)
      ansible.builtin.systemd_service:
        name: docker
        state: restarted
        enabled: true
      when: ansible_service_mgr == "systemd"

    - name: Start Docker (no systemd in this WSL)
      ansible.builtin.command: service docker restart
      when: ansible_service_mgr != "systemd"
      changed_when: true

    - name: Wait for the Docker socket
      ansible.builtin.wait_for:
        path: /var/run/docker.sock
        timeout: 60

    - name: Ask Docker for its version
      community.docker.docker_host_info:
      register: docker_info

    - name: Summary
      ansible.builtin.debug:
        msg: "Docker {{ docker_info.host_info.ServerVersion }} is running ({{ ansible_service_mgr }})."
```

---

### build custom Nginx images for Ubuntu, Mint, and Rocky, sets up a dedicated Docker network, and launches all three containers with static IPs and host port mappings

```
nano playbook1/dockerlaunch.yml
```

### paste this

```
- name: "Step 3 - Launch Docker + 3 containers"
  hosts: lab
  gather_facts: false

  tasks:

  - name: Make sure Docker is up
    community.docker.docker_host_info:

  - name: Check which rootfs tarballs exist
    ansible.builtin.stat:
    path: "{{ images_dir }}/{{ item.name }}.tar.gz"
    loop: "{{ distros }}"
    loop_control:
    label: "{{ item.name }}"
    register: tarballs

  - name: Pull the image to export (only for distros with no tarball yet)
    community.docker.docker_image_pull:
    name: "{{ item.item.export_from }}"
    loop: "{{ tarballs.results }}"
    loop_control:
    label: "{{ item.item.name }}"
    when: not item.stat.exists and item.item.export_from is defined

  - name: Export it to images/<name>.tar.gz
    ansible.builtin.shell: |
    set -euo pipefail
    cid=$(docker create {{ item.item.export_from }} /bin/true)
        docker export "$cid" | gzip > "{{ images_dir }}/{{ item.item.name }}.tar.gz"
    docker rm "$cid" >/dev/null
    args:
    executable: /bin/bash
    creates: "{{ images_dir }}/{{ item.item.name }}.tar.gz"
    loop: "{{ tarballs.results }}"
    loop_control:
    label: "{{ item.item.name }}"
    when: not item.stat.exists and item.item.export_from is defined

  - name: Look for existing base images
    community.docker.docker_image_info:
    name: "cloudplus/{{ item.name }}-base:latest"
    loop: "{{ distros }}"
    loop_control:
    label: "{{ item.name }}"
    register: base_info

  - name: Import each rootfs tar.gz as a base image
    ansible.builtin.command: >-
    docker import {{ images_dir }}/{{ item.item.name }}.tar.gz
    cloudplus/{{ item.item.name }}-base:latest
    loop: "{{ base_info.results }}"
    loop_control:
    label: "{{ item.item.name }}"
    when: item.images | length == 0
    changed_when: true

  - name: Create a build folder per distro
    ansible.builtin.file:
    path: "{{ build_dir }}/{{ item.name }}"
    state: directory
    mode: "0755"
    loop: "{{ distros }}"
    loop_control:
    label: "{{ item.name }}"

  - name: Render each Dockerfile
    ansible.builtin.template:
    src: "{{ project_root }}/templates/Dockerfile.j2"
    dest: "{{ build_dir }}/{{ item.name }}/Dockerfile"
    mode: "0644"
    loop: "{{ distros }}"
    loop_control:
    label: "{{ item.name }}"
    register: dockerfiles

  - name: Build the web images (nginx on each distro)
    community.docker.docker_image_build:
    name: "cloudplus/{{ item.item.name }}-web"
    tag: latest
    path: "{{ build_dir }}/{{ item.item.name }}"
    rebuild: "{{ 'always' if item.changed else 'never' }}"
    network: host
    loop: "{{ dockerfiles.results }}"
    loop_control:
    label: "{{ item.item.name }}"

  - name: Create the public bridge network
    community.docker.docker_network:
    name: "{{ docker_network.name }}"
    driver: bridge
    ipam_config: - subnet: "{{ docker_network.subnet }}"
    gateway: "{{ docker_network.gateway }}"
    state: present

  - name: Launch the 3 containers, each pinned to its own IP
    community.docker.docker_container:
    name: "{{ item.container }}"
    image: "cloudplus/{{ item.name }}-web:latest"
    hostname: "{{ item.container }}"
    networks: - name: "{{ docker_network.name }}"
    ipv4_address: "{{ item.ip }}"
    network_mode: "{{ docker_network.name }}"
    published_ports: - "{{ item.host_port }}:80"
    dns_servers: "{{ docker_dns }}"
    env:
    TZ: "{{ timezone }}"
    restart_policy: unless-stopped
    state: started
    loop: "{{ distros }}"
    loop_control:
    label: "{{ item.container }} -> {{ item.ip }}"

  - name: Read back each container's IP
    community.docker.docker_container_info:
    name: "{{ item.container }}"
    loop: "{{ distros }}"
    loop_control:
    label: "{{ item.container }}"
    register: cinfo

  - name: Check every container got the IP it was assigned
    ansible.builtin.assert:
    that: >-
    item.container.NetworkSettings.Networks[docker_network.name].IPAddress == item.item.ip
    fail_msg: "{{ item.item.container }} did not get {{ item.item.ip }}"
    quiet: true
    loop: "{{ cinfo.results }}"
    loop_control:
    label: "{{ item.item.container }}"

  - name: Summary
    ansible.builtin.debug:
    msg: "{{ distros | map(attribute='container') | zip(distros | map(attribute='ip')) | map('join', ' = ') | list }}"

```

---

### configure the Linux operating system environment inside all three running containers

```
nano playbook1/linux.yml
```

### paste this

```
- name: "Step 4 - Configure Linux in each container"
  hosts: lab
  gather_facts: false

  tasks:
    - name: Install base tools (apt distros)
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv:
          - /bin/sh
          - -c
          - >-
            export DEBIAN_FRONTEND=noninteractive &&
            apt-get update -qq &&
            apt-get install -y -qq --no-install-recommends
            curl ca-certificates tzdata procps iproute2 iputils-ping nano &&
            rm -rf /var/lib/apt/lists/*
      loop: "{{ distros | selectattr('pkg', 'eq', 'apt') | list }}"
      loop_control:
        label: "{{ item.container }}"
      changed_when: false

    - name: Install base tools (dnf distros)
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv:
          - /bin/sh
          - -c
          - >-
            dnf -y -q install --allowerasing
            curl ca-certificates tzdata procps-ng iproute iputils nano shadow-utils &&
            dnf clean all
      loop: "{{ distros | selectattr('pkg', 'eq', 'dnf') | list }}"
      loop_control:
        label: "{{ item.container }}"
      changed_when: false

    - name: Set the timezone
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv:
          - /bin/sh
          - -c
          - "ln -sf /usr/share/zoneinfo/{{ timezone }} /etc/localtime && echo {{ timezone }} > /etc/timezone"
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
      changed_when: false

    - name: Create a non-root 'app' user
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv: [/bin/sh, -c, "id app >/dev/null 2>&1 || useradd -m -s /bin/bash app"]
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
      changed_when: false

    - name: Write a login banner with the container's name and IP
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv:
          - /bin/sh
          - -c
          - >-
            printf 'CloudPlus lab\nContainer: %s\nIP: %s\nOS: %s\n'
            '{{ item.container }}' '{{ item.ip }}'
            "$(. /etc/os-release && echo $PRETTY_NAME)" > /etc/motd
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
      changed_when: false

    - name: Check each container's IP and internet access
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv:
          - /bin/sh
          - -c
          - >-
            ip -4 -o addr show eth0 | awk '{print $4}' &&
            curl -s -o /dev/null -w 'internet HTTP %{http_code}\n' --max-time 15 https://example.com
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
      register: net_check
      changed_when: false
      failed_when: >-
        net_check.rc != 0 or
        (item.ip ~ '/') not in net_check.stdout

    - name: Read each OS name
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv: [/bin/sh, -c, ". /etc/os-release && echo $PRETTY_NAME"]
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
      register: osrel
      changed_when: false

    - name: Summary
      ansible.builtin.debug:
        msg: "{{ item.item.container }} ({{ item.item.ip }}): {{ item.stdout }}"
      loop: "{{ osrel.results }}"
      loop_control:
        label: "{{ item.item.container }}"
```

### final deployment and verification playbook that copies your CLOUDPLUS HTML files and customized Nginx configurations into all three containers, reloads Nginx, and tests every endpoint

```
nano playbook1/web.yml
```

### paste this

```
- name: "Step 5 - Web content on every container IP"
  hosts: lab
  gather_facts: false

  tasks:
    - name: Make the webroot in each container
      community.docker.docker_container_exec:
        container: "{{ item.container }}"
        argv: [mkdir, -p, "{{ web_root }}"]
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
      changed_when: false

    - name: Copy the HTML files into each container
      community.docker.docker_container_copy_into:
        container: "{{ item.0.container }}"
        path: "{{ web_src }}/{{ item.1 }}"
        container_path: "{{ web_root }}/{{ item.1 }}"
        mode: "0644"
      loop: "{{ distros | product(web_files) | list }}"
      loop_control:
        label: "{{ item.0.container }}: {{ item.1 }}"

    - name: Render an nginx config per container
      ansible.builtin.template:
        src: "{{ project_root }}/templates/nginx.conf.j2"
        dest: "{{ build_dir }}/{{ item.name }}/nginx.conf"
        mode: "0644"
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"

    - name: Install the nginx config
      community.docker.docker_container_copy_into:
        container: "{{ item.container }}"
        path: "{{ build_dir }}/{{ item.name }}/nginx.conf"
        container_path: /etc/nginx/nginx.conf
        mode: "0644"
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
      register: nginx_conf

    - name: Test and reload nginx where the config changed
      community.docker.docker_container_exec:
        container: "{{ item.item.container }}"
        argv: [/bin/sh, -c, "nginx -t && nginx -s reload"]
      loop: "{{ nginx_conf.results }}"
      loop_control:
        label: "{{ item.item.container }}"
      when: item.changed

    - name: Request each page by container IP
      ansible.builtin.uri:
        url: "http://{{ item.0.ip }}/{{ item.1 }}"
        status_code: 200
        timeout: 10
      loop: "{{ distros | product(web_files) | list }}"
      loop_control:
        label: "http://{{ item.0.ip }}/{{ item.1 }}"
      register: by_ip
      retries: 5
      delay: 2
      until: by_ip.status == 200

    - name: Request the index by localhost port (what Windows uses)
      ansible.builtin.uri:
        url: "http://localhost:{{ item.host_port }}/"
        status_code: 200
        timeout: 10
        return_content: false
      loop: "{{ distros }}"
      loop_control:
        label: "http://localhost:{{ item.host_port }}/"

    - name: Where to open the sites
      ansible.builtin.debug:
        msg:
          - "{{ item.container }} ({{ item.name }})"
          - "  WSL / Windows with route: http://{{ item.ip }}/  and  http://{{ item.ip }}/login.html"
          - "  Windows browser:          http://localhost:{{ item.host_port }}/"
      loop: "{{ distros }}"
      loop_control:
        label: "{{ item.container }}"
```

---

### runs all five steps yml

```
nano run.yml
```

### paste this

```
- name: Playbook 2 - CloudPlus Docker lab
  hosts: lab
  gather_facts: false
  become: false
  tasks:
    - name: Starting the lab build
      ansible.builtin.debug:
        msg: "requirement -> install -> dockerlaunch -> linux -> web"
      tags: always

- import_playbook: playbook1/requirement.yml
  tags: [requirement]
- import_playbook: playbook1/install.yml
  tags: [install]
- import_playbook: playbook1/dockerlaunch.yml
  tags: [dockerlaunch]
- import_playbook: playbook1/linux.yml
  tags: [linux]
- import_playbook: playbook1/web.yml
  tags: [web]
```

---

## Step 4 Verify and run all

### verify the files

```
find . -type f | sort
```

---

### Check the YAML before proceeding

```
python3 -c "import yaml,glob; [yaml.safe_load(open(f)) for f in glob.glob('**/*.yml', recursive=True)]; print('YAML OK')"
```

---

### Install the Ansible collections

```
ansible-galaxy collection install -r requirements.yml
```

---

### Verify the setup

```
ansible-inventory --graph
ansible lab -m ping
ansible-playbook run.yml --syntax-check
```

---

### Verify the group_vars/all.yml if m value is changed

```
cat group_vars/all.yml
```

### Run it step-by-step

```
ansible-playbook playbook1/requirement.yml -K
ansible-playbook playbook1/install.yml -K
ansible-playbook playbook1/dockerlaunch.yml -K
ansible-playbook playbook1/linux.yml -K
ansible-playbook playbook1/web.yml -K
```

---

### Just to make sure (optional), run it all

```
run it all
```

---

### Verify if it is running

```
sudo docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}'
sudo docker network inspect cloudplus_net --format '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{"\n"}}{{end}}'
```

---

### Containers of IP address

```
Containers of IP address
```

- **Notes:** for c in web-ubuntu web-mint web-rocky; do sudo docker exec $c cat /etc/motd; echo; done

---

### Opening them browsers

```
http://localhost:8081
http://localhost:8082
http://localhost:8083
```
