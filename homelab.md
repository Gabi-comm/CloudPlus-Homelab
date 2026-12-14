# DAY 1 HOME LAB – BUILD THE CLOUD TOPOLOGY (RIVAN CONSOLE)

- **Note:** Do setup.md first. Your VM is ON and the console opens at http://&lt;VM-IP&gt;
- **Note:** &lt;VM-IP&gt; = the address on your VM screen ("Console URL"). The screenshots show 208.8.8.129.
- **Note:** &lt;name&gt; = your first name, lowercase (the screenshots use juan)
- **Note:** Each step ends with a CHECK. Don't go to the next step until the check passes.

- what you will build:

```text
  Your PC (browser / SecureCRT) ──► http://<VM-IP>  (Rivan VM = your "cloud")
        │
        └─ VPC student-vpc 10.100.0.0/16   (region ap-southeast-1)
             ├─ public-a   10.100.1.0/24 (1a)  ── public-rt: 0.0.0.0/0 → student-igw
             │     └─ web-1 (Ubuntu 24.04, web-sg, public IP)
             ├─ private-a  10.100.2.0/24 (1a) ┐  main route table: local only
             └─ private-b  10.100.3.0/24 (1b) ┘
                   └─ student-db (MySQL, db-sg)
```

```text
  S3 (outside the VPC)
     rivan-<name>     private  (access keys, website backup)
     forsale-<name>   public   (static website "For Sale!")
```

| Item | Value |
|---|---|
| VPC | `student-vpc` · `10.100.0.0/16` |
| Subnets | `public-a` 10.100.1.0/24 (1a) · `private-a` 10.100.2.0/24 (1a) · `private-b` 10.100.3.0/24 (1b) |
| Internet gateway | `student-igw` |
| Route table | `public-rt`: `0.0.0.0/0 → student-igw`, associated with `public-a` |
| Security groups | `web-sg` (22, 80, ICMP) · `db-sg` (3306 from web-sg) |
| Key pair | `student-key` (.pem) |
| EC2 | `web-1`: Ubuntu Server 24.04, t3.micro, public-a |
| RDS | `student-db`: MySQL, subnet group `student-db-subnets` |
| S3 | `rivan-<name>` (private) · `forsale-<name>` (public website) |

---

## Step 1 – Create your console account

### BROWSER

```text
http://<VM-IP>
```

- click Create account

![Landing page](img/homelab/01-landing.png)

- fill in:

| Field | Value |
|---|---|
| Root user email address | `<name>@rivan.local` (any email, it stays inside the VM) |
| Rivan account name | `<name>-homelab` |

- → Verify email address

![Sign up](img/homelab/02-signup.png)

- type the characters you see -> Submit

![Security check](img/homelab/03-security-check.png)

- → Send verification code
- the code goes to the VM's own mail inbox. Open it in a NEW TAB:

```text
http://<VM-IP>:8025
```

![Verification code in Mailpit](img/homelab/05-mail-code.png)

- type the 6 digits in the console -> Verify

![Verify code](img/homelab/04-verify-code.png)

- set your root password (twice) -> Create account
- **Note:** write it down. Nobody can recover it for you at home.

![Password](img/homelab/06-password.png)

- **CHECK:** Console Home opens, your account name is top right, region = Asia Pacific (Singapore)

![Console home](img/homelab/07-console-home.png)

---

## Step 2 – Look at the default VPC first

### CONSOLE

```text
Search: VPC -> Your VPCs
```

![Default VPC](img/homelab/08-default-vpc.png)

- **CHECK:** one VPC, IPv4 CIDR 172.31.0.0/16, Default VPC = Yes
- **Note:** every new account gets a default VPC. We build our own so WE choose the IP plan, which subnets are private, and who can talk to whom.

---

## Step 3 – Create your VPC

### CONSOLE

```text
VPC -> Your VPCs -> Create VPC
```

| Field | Value |
|---|---|
| Resources to create | VPC only |
| Name tag | `student-vpc` |
| IPv4 CIDR | `10.100.0.0/16` |
| IPv6 / Tenancy | No IPv6 / Default |

![Create VPC](img/homelab/09-create-vpc.png)

- → Create VPC

![VPC created](img/homelab/10-vpc-created.png)

- **CHECK:** Success, you see the new vpc-… ID

---

## Step 4 – Create three subnets

### CONSOLE

```text
VPC -> Subnets -> Create subnet
```

- VPC ID: student-vpc
- press "Add new subnet" twice so you have 3 boxes

| # | Subnet name | Availability Zone | IPv4 subnet CIDR |
|---|---|---|---|
| 1 | `public-a` | ap-southeast-1a | `10.100.1.0/24` |
| 2 | `private-a` | ap-southeast-1a | `10.100.2.0/24` |
| 3 | `private-b` | ap-southeast-1b | `10.100.3.0/24` |

![Create subnets](img/homelab/11-create-subnets.png)

- → Create subnet

![Subnets list](img/homelab/12-subnets-list.png)

- **CHECK:** 3 subnets, all Available, all in student-vpc
- try it: create one more subnet 10.100.1.128/25 -> REFUSED (it overlaps public-a). Cancel.

---

## Step 5 – Internet gateway

### CONSOLE

```text
VPC -> Internet gateways -> Create internet gateway
```

- Name tag: student-igw -> Create internet gateway

![Create IGW](img/homelab/13-create-igw.png)

- tick student-igw -> Actions -> Attach to VPC -> student-vpc -> Save changes

![Attach IGW](img/homelab/14-attach-igw.png)

- **CHECK:** press the refresh button. State = Attached, VPC = student-vpc

![IGW attached](img/homelab/15-igw-attached.png)

---

## Step 6 – Public route table

### CONSOLE

```text
VPC -> Route tables -> Create route table
```

- Name: public-rt   VPC: student-vpc -> Create route table

![Create route table](img/homelab/16-create-rt.png)

- Routes tab -> Edit routes -> Add route

| Destination | Target |
|---|---|
| `0.0.0.0/0` | Internet Gateway: `student-igw` |

- → Save changes

![Edit routes](img/homelab/17-edit-routes.png)

- Subnet associations tab -> Edit subnet associations -> tick public-a ONLY -> Save associations

![Subnet association](img/homelab/18-subnet-association.png)

- **CHECK:** public-rt has 2 routes, both Active: 10.100.0.0/16 -> local, 0.0.0.0/0 -> igw-…
- **CHECK:** public-rt explicit association = public-a. private-a and private-b stay on the Main table.

![Routes check](img/homelab/19-routes-check.png)

- **Note:** a subnet is "public" because of its route to an internet gateway, not because of its name

---

## Step 7 – Security groups

### CONSOLE

```text
VPC -> Security groups -> Create security group
```

- web-sg

| Field | Value |
|---|---|
| Name | `web-sg` |
| Description | `SSH, HTTP and ping for web servers` |
| VPC | `student-vpc` |

- Inbound rules -> Add rule (3 times)

| Type | Port | Source |
|---|---|---|
| SSH | 22 | `0.0.0.0/0` |
| HTTP | 80 | `0.0.0.0/0` |
| All ICMP | – | `10.100.0.0/16` |

![web-sg](img/homelab/20-web-sg.png)

- → Create security group
- copy the sg-… ID of web-sg, you need it for db-sg

- db-sg

| Field | Value |
|---|---|
| Name | `db-sg` |
| Description | `MySQL only from web-sg` |
| VPC | `student-vpc` |

| Type | Port | Source |
|---|---|---|
| MySQL/Aurora | 3306 | the **sg-… ID of web-sg** (not an IP) |

![db-sg](img/homelab/21-db-sg.png)

- → Create security group

- **CHECK:** web-sg = 3 permission entries, db-sg = 1, both in student-vpc

![Security groups](img/homelab/22-sg-list.png)

- **Note:** db-sg means "only things wearing the web-sg badge may reach MySQL"

---

## Step 8 – Key pair and the web server (EC2)

### CONSOLE

```text
EC2 -> Instances -> Launch instances
```

| Field | Value |
|---|---|
| Name | `web-1` |
| AMI | **Ubuntu Server 24.04 LTS** |
| Instance type | `t3.micro` |

![Name, AMI, type](img/homelab/23-launch-ami.png)

- Key pair -> Create new key pair -> student-key, RSA, .pem -> Create key pair
- the browser downloads student-key.pem -> KEEP IT (Downloads folder). It is the only copy.

![Key pair](img/homelab/24-key-pair.png)

- Network settings

| Field | Value |
|---|---|
| VPC | `student-vpc` |
| Subnet | `public-a` |
| Auto-assign public IP | Enable |
| Firewall | Select existing security group -> tick **web-sg** |
| Storage | 8 GiB gp3 |

![Network settings](img/homelab/25-launch-network.png)

- Advanced details -> User data, paste this (REQUIRED for SecureCRT):

```bash
#!/bin/bash
echo 'PubkeyAcceptedAlgorithms +ssh-rsa' > /etc/ssh/sshd_config.d/10-securecrt.conf
service ssh reload
```

![User data](img/homelab/25b-user-data.png)

- **Note:** Ubuntu 24.04 refuses SecureCRT 8.1's old RSA signature (ssh-rsa / SHA-1). Without these lines: "Public-key authentication with the server for user ubuntu failed".
- **Note:** save the 3 lines in Notepad. You paste them into every Ubuntu instance you launch.

- → Launch instance

- **CHECK:** EC2 -> Instances: web-1 = Running, private IP 10.100.1.x, key student-key, SG web-sg

![Instance running](img/homelab/26-instance-running.png)

- log in with SecureCRT: first find the SSH port

### CONSOLE

```text
tick web-1 -> Connect -> SSH client tab -> read Hostname (<VM-IP>) and Port (22xxx)
```

![SSH client tab](img/homelab/27-connect-ssh.png)

### SECURECRT

```text
Quick Connect
```

| Field | Value |
|---|---|
| Protocol | SSH2 |
| Hostname | `<VM-IP>` |
| Port | `22xxx` (from the SSH client tab) |
| Username | `ubuntu` |
| Authentication | tick only **PublicKey** (untick the others) |

![Quick Connect](img/homelab/27b-securecrt-quick-connect.png)

- select PublicKey -> Properties -> Use identity or certificate file -> type the full path:

```text
C:\Users\<you>\Downloads\student-key.pem
```

- **Note:** the "..." file dialog only lists *.pub files, so type the path instead of browsing

![PublicKey properties](img/homelab/27c-securecrt-publickey.png)

- → OK -> Connect -> Accept & Save

![SecureCRT logged in to web-1](img/homelab/28a-securecrt-login.png)

### WEB-1

```bash
hostname -I
curl -sI https://www.google.com | head -1
```

![hostname and internet check](img/homelab/28b-securecrt-web1.png)

- **Note:** hostname -I shows 10.100.1.x (your VPC address). The 100.64.x.x one is the lab's internal link, ignore it.
- **Note:** "HTTP/2 200" = web-1 has internet (thanks to the IGW route)

- no SecureCRT login? Backup: Connect -> EC2 Instance Connect -> Connect (browser terminal)

![EC2 Instance Connect](img/homelab/28-instance-connect.png)

- SG test: remove the SSH rule from web-sg -> SecureCRT is refused. Put it back.

---

## Step 9 – The database (RDS) in the private subnets

### CONSOLE

```text
RDS -> Subnet groups -> Create DB subnet group
```

| Field | Value |
|---|---|
| Name | `student-db-subnets` |
| VPC | `student-vpc` |
| Subnets | tick **private-a** and **private-b** |

![DB subnet group](img/homelab/29-db-subnet-group.png)

- → Create DB subnet group

### CONSOLE

```text
RDS -> Databases -> Create database -> Standard create
```

| Field | Value |
|---|---|
| Engine | MySQL Community |
| Template | Free tier |
| DB instance identifier | `student-db` |
| Master username | `admin` |
| Password | Auto generate password |
| Instance class | `db.t3.micro` |

![Engine and settings](img/homelab/30-rds-engine.png)

| Connectivity | Value |
|---|---|
| DB subnet group | `student-db-subnets` |
| Public access | **No** |
| VPC security groups | **db-sg** only |
| Initial database name | `labdb` |

![Connectivity](img/homelab/31-rds-connectivity.png)

- → Create database
- COPY THE PASSWORD NOW (Notepad). It is shown only once.

![Password shown once](img/homelab/32-rds-password.png)

- **CHECK:** status Creating -> Available (first DB takes 1–3 minutes)
- open student-db: copy the endpoint under "From an EC2 instance in the same VPC"

![RDS available](img/homelab/33-rds-available.png)

- connect from web-1 (SecureCRT). One line at a time:

### WEB-1

```bash
sudo apt-get update
sudo apt-get install -y mysql-client
mysql -h <endpoint inside the VPC> -u admin -p -e "SELECT VERSION();"
```

- paste the password (right click in SecureCRT) -> it prints the MySQL version
- **Note:** "Access denied" = the password has an extra space or a missing character. Copy it again.

- make a small table (one line):

### WEB-1

```bash
mysql -h <endpoint inside the VPC> -u admin -p labdb -e "CREATE TABLE items (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(50), price DECIMAL(8,2)); INSERT INTO items (name, price) VALUES ('Router', 3500), ('Switch', 2200), ('Cable', 150); SELECT * FROM items;"
```

![items table from web-1](img/homelab/33b-mysql.png)

- negative test: remove the 3306 rule from db-sg -> the same mysql command hangs. Put it back.

---

## Step 10 – S3: private bucket and access keys

### CONSOLE

```text
S3 -> Create bucket
```

- Bucket name: rivan-&lt;name&gt;   (keep "Block all public access" ON) -> Create bucket

![Private bucket](img/homelab/34-create-bucket-private.png)

- access key: account menu (top right) -> Security credentials

![Account menu](img/homelab/43-account-menu.png)

- Create access key -> COPY the Access key ID and Secret access key (secret shown once)

![Access keys](img/homelab/44-access-keys.png)

- tick "I understand…" -> Create access key -> Show -> copy BOTH into Notepad -> Done

![Access key created](img/homelab/44b-access-key-created.png)

- **Note:** the secret is shown ONCE. Lost it? Delete the key and create a new one.

- open RivanShell (the >_ icon in the header)

![RivanShell](img/homelab/45-rivanshell.png)

### RIVANSHELL

```bash
aws configure
```

- Access key ID: &lt;yours&gt;   Secret: &lt;yours&gt;   region: ap-southeast-1   output: json

```bash
aws s3 ls
```

- **CHECK:** aws s3 ls lists rivan-&lt;name&gt; (and forsale-&lt;name&gt; after Step 11)

![aws s3 ls](img/homelab/45b-aws-s3-ls.png)

- **Note:** this screenshot is from web-1 in Step 12. In RivanShell it looks the same.
- **Note:** aws configure shows the OLD value in [ ]. Type the new value; don't let the [ ] text confuse you.

---

## Step 11 – Static website on S3 ("For Sale!")

- the site files are in the CLOUDPLUS repo, folder s3_website (your instructor shares it)
- copy the whole s3_website folder to your Desktop

- create a PUBLIC bucket

### CONSOLE

```text
S3 -> Create bucket
```

- Bucket name: forsale-&lt;name&gt;
- UNTICK "Block all public access" -> tick "I acknowledge…" -> Create bucket

![Public bucket](img/homelab/35-create-bucket-public.png)

- upload: open forsale-&lt;name&gt; -> Upload
- Add files -> the 7 files: index.html signin.html signup.html user.html admin.html error.html rivan-logo.png
- Add folder -> css     Add folder -> js     Add folder -> UI-cloud
- → Upload

![Upload](img/homelab/36-upload.png)

- **CHECK:** Objects = 7 files + folders css/ js/ UI-cloud/

![Objects](img/homelab/37-objects.png)

- website hosting: Properties -> Static website hosting -> Edit

| Field | Value |
|---|---|
| Static website hosting | Enable |
| Hosting type | Host a static website |
| Index document | `index.html` |
| Error document | `error.html` |

- → Save changes

![Website hosting](img/homelab/38-website-hosting.png)

- the Bucket website endpoint appears at the bottom of Properties

![Website endpoint](img/homelab/39-website-endpoint.png)

- open it now -> 403 Access Denied (hosting ON, but the objects are not public yet)

- bucket policy: Permissions -> Bucket policy -> paste (your bucket name!) -> Save changes

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadForWebsite",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::forsale-<name>/*"
    }
  ]
}
```

![Bucket policy](img/homelab/40-bucket-policy.png)

### BROWSER

```text
http://<VM-IP>/s3-website/forsale-<name>/
```

- **Note:** keep the / at the end, or the page loads without styles

![For Sale! home](img/homelab/41-forsale-home.png)

- **CHECK:** home page with logo and FOR SALE!
- **CHECK:** Sign in user@rivan.test / pass -> The Shop.   admin@rivan.test / pass -> Role Manager

![The Shop](img/homelab/41b-forsale-shop.png)

![Role Manager](img/homelab/41c-forsale-admin.png)

- **CHECK:** http://&lt;VM-IP&gt;/s3-website/forsale-&lt;name&gt;/nothing.html -> the "Sold out!" 404 page

![404 page](img/homelab/42-forsale-404.png)

---

## Step 12 – Final project: the shop on web-1 with nginx roles

- same as Day 1 in class (day1_cloudinfra.md Step 12), with your VM address
- in web-1 (SecureCRT), ONE line at a time:

### WEB-1

```bash
sudo apt-get update && sudo apt-get install -y nginx apache2-utils
sudo mkdir -p /var/www/site && sudo chown -R ubuntu:ubuntu /var/www/site
aws configure
```

- same access key as Step 10, region ap-southeast-1, output json

```bash
aws s3 sync s3://forsale-<name>/ /var/www/site/
find /var/www/site -type f | wc -l
```

- **Note:** must print 20

![Site copied from S3](img/homelab/46-s3-sync.png)

- accounts: juan = user, boss = admin (in the screenshots every password is: pass)

### WEB-1

```bash
sudo htpasswd -c /etc/nginx/users.htpasswd juan
sudo htpasswd /etc/nginx/users.htpasswd boss
sudo htpasswd -c /etc/nginx/admins.htpasswd boss
```

- **Note:** each one asks the password twice. Nothing shows while typing.
- **Note:** -c = CREATE a new file. Use -c only on the FIRST user of each file, or you wipe the others.

![htpasswd](img/homelab/47-htpasswd.png)

- **CHECK:** users file = juan + boss, admins file = boss

### WEB-1

```bash
sudo cat /etc/nginx/users.htpasswd
sudo cat /etc/nginx/admins.htpasswd
```

![htpasswd files](img/homelab/47b-htpasswd-files.png)

- nginx config (paste the whole block at once)

### WEB-1

```bash
sudo tee /etc/nginx/sites-available/site >/dev/null <<'NGINX'
server {
    listen 80 default_server;
    root /var/www/site;
    index index.html;
    absolute_redirect off;
    error_page 404 /error.html;

    location / {
        try_files $uri $uri/ =404;
    }
    location = /user.html {
        auth_basic "Staff area";
        auth_basic_user_file /etc/nginx/users.htpasswd;
    }
    location = /admin.html {
        auth_basic "Admin panel";
        auth_basic_user_file /etc/nginx/admins.htpasswd;
    }
}
NGINX
```

- turn it on, one line at a time

### WEB-1

```bash
sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/site /etc/nginx/sites-enabled/site
sudo nginx -t
sudo service nginx restart
sudo mkdir -p /etc/rivan && echo nginx | sudo tee -a /etc/rivan/autostart
```

- test it from web-1 first (200 = OK, 401 = login needed, 404 = not found)

### WEB-1

```bash
curl -s -o /dev/null -w "home %{http_code}\n" http://localhost/
curl -s -o /dev/null -w "user.html %{http_code}\n" http://localhost/user.html
curl -s -o /dev/null -w "admin.html %{http_code}\n" http://localhost/admin.html
curl -s -o /dev/null -w "nothing.html %{http_code}\n" http://localhost/nothing.html
curl -s -o /dev/null -w "juan user.html %{http_code}\n" -u juan:pass http://localhost/user.html
curl -s -o /dev/null -w "juan admin.html %{http_code}\n" -u juan:pass http://localhost/admin.html
curl -s -o /dev/null -w "boss admin.html %{http_code}\n" -u boss:pass http://localhost/admin.html
```

- **Note:** change pass to YOUR passwords

![nginx test](img/homelab/48-nginx-test.png)

- **CHECK:** 200, 401, 401, 404, 200, 401, 200

- find the web port: EC2 -> web-1 -> Connect -> "Published ports: 80 -> 22xxx"

### BROWSER (Incognito, Ctrl+Shift+N)

```text
http://<VM-IP>:22xxx
```

![Shop on web-1](img/homelab/49-shop-on-web1.png)

- **CHECK:** home page opens with no login
- **CHECK:** /user.html asks for a login (Cancel -> 401) -> juan works
- **CHECK:** /admin.html -> juan refused, boss works (new Incognito window each time)

![401 without login](img/homelab/49b-shop-401.png)

- **Note:** after the nginx login the shop's own Sign in page appears. That's the second lock: nginx (juan / boss) guards the server, the page itself still wants user@rivan.test / pass.

![After the nginx login](img/homelab/49c-after-juan-login.png)

- backup the site to the private bucket

### WEB-1

```bash
aws s3 sync /var/www/site s3://rivan-<name>/site/
aws s3 ls s3://rivan-<name>/site/ --recursive
```

![Backup in rivan-<name>](img/homelab/50-backup.png)

---

## Cleanup (in this order, so the cost card stops)

1. RDS: student-db -> Actions -> Delete (untick final snapshot) -> then the DB subnet group
2. EC2: web-1 -> Instance state -> Terminate
3. Security groups: db-sg, then web-sg
4. Route table public-rt: remove the subnet association, delete it
5. Internet gateway: Detach from VPC, then Delete
6. Subnets, then the VPC
7. S3: Empty, then Delete forsale-&lt;name&gt; (and rivan-&lt;name&gt; if you don't need the backup)
- then shut down the VM

### RIVAN-VM

```bash
sudo poweroff
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Console doesn't open | Check the address on the VM screen (setup.md Step 5). Use http://. Wait 2–4 minutes after power on. |
| Browser: "too many redirects" after a console reset | Your browser still has the old login. Clear cookies for &lt;VM-IP&gt; or use an Incognito window. |
| No verification email | Open `http://<VM-IP>:8025`. Wait 10 s and refresh. Press "Resend code" in the console. |
| "CIDR overlaps" | Use a range inside 10.100.0.0/16 that no other subnet uses. |
| Can't add `0.0.0.0/0 → IGW` | Attach the IGW to student-vpc first (Step 5). |
| IGW still Detached | Press the refresh button on the list. |
| SecureCRT: "Public-key authentication with the server for user ubuntu failed" | web-1 was launched without the Step 8 User data. Terminate it and launch again with the 3 lines, or log in with Connect -> EC2 Instance Connect and run the 2 lines with `sudo`. |
| SecureCRT file dialog doesn't show the .pem | It only lists *.pub. Type the full path of the .pem in "File name". |
| SecureCRT: connection refused / timed out | Wrong port (use the one on the SSH client tab), web-1 not Running, or web-sg has no SSH rule. |
| SecureCRT: "no supported authentication methods" | Username must be `ubuntu`; pick the .pem under PublicKey -> Properties. |
| `apt-get` can't download on web-1 | web-1 must be in public-a with a public IP, and public-rt must have 0.0.0.0/0 → IGW. |
| `mysql` hangs | db-sg source must be web-sg, and web-1 must use web-sg. |
| RDS stuck in Creating | The first DB starts a MySQL container. Wait 3 minutes. In the VM: `docker ps`. |
| S3 website 403 | No bucket policy, or the policy names another bucket. |
| "blockPublicPolicy" when saving the policy | Permissions -> Block public access -> Edit -> untick all -> save, then save the policy again. |
| Website without styles/pictures | URL lost the last `/`, or folders were uploaded as loose files (use Add folder). |
| `aws` says AccessDenied / NoSuchBucket | The access key is from another account, or the bucket name is wrong. |
| Shop: no "80 → 22xxx" under Published ports | web-sg has no HTTP 80 rule, or web-1 has no public IP. |
| Site gone after stopping web-1 | Run the last line of the "turn it on" block (autostart). |
