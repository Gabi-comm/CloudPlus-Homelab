# GIT & GITHUB LAB – VERSION CONTROL FROM YOUR PC TO GITHUB

- **Note:** Every command runs in **cmd** (Command Prompt) unless the step says otherwise.
- **Note:** `<...>` = replace with your own value (example: `<your-username>` -> `juandelacruz`)
- **Note:** Each step ends with a CHECK. Don't go to the next step until the check passes.

- what you will build:

```text
  Your PC (cmd)                                GitHub.com
  ┌──────────────────────────────┐            ┌──────────────────────────────┐
  │ Documents\git-m              │  git push  │ <your-username>/git-m        │
  │   working files              │ ─────────► │   same history, online       │
  │   .git  (all history)        │ ◄───────── │   branches, releases         │
  └──────────────────────────────┘  git pull  └──────────────────────────────┘

  Team (Step 15)
     <lead-username>/class-directory
        main  (locked: changes only through an approved Pull Request)
        ├─ feature/profile-<member1>  ── PR ──► main
        └─ feature/profile-<member2>  ── PR ──► main
```

| Item | Value |
|---|---|
| Tools | Git, GitHub CLI (`gh`), Notepad |
| Practice repo | `git-m` in `Documents` |
| Team repo | `class-directory` (Step 15) |
| Account | your own GitHub account |

---

## Step 1 – Install the GitHub CLI (gh)

- check if you already have it

### cmd

```bat
gh --version
```

- "'gh' is not recognized" -> install it:

### cmd

```bat
winget install --id GitHub.cli
```

- **Note:** close cmd and open it again so it sees the new install

### cmd

```bat
gh --version
```

- **CHECK:** it prints a version (example: gh version 2.x.x)

- `winget` is not recognized? Install it by hand:

1. Go to https://cli.github.com
2. Click **Download for Windows** (.msi file)
3. Open the file -> Next, Next -> Finish
4. Close cmd, open it again, run `gh --version`

---

## Step 2 – Install Git

### cmd

```bat
git --version
```

- not installed -> install it:

### cmd

```bat
winget install --id Git.Git -e --source winget
```

- **Note:** close cmd and open it again

### cmd

```bat
git --version
```

- **CHECK:** it prints a version (example: git version 2.x.x)

![gh and git versions](img/git/01-versions.png)
- **Note:** still "not recognized"? Restart the PC.

- `winget` is not recognized? Install it by hand:

1. Go to https://git-scm.com/download/win
2. Download the **64-bit Git for Windows Setup**
3. Open the file -> Next, Next. Change only these two screens:
   - **Choosing the default editor** -> **Notepad**
   - **Adjusting the name of the initial branch** -> **Override** -> `main`
4. Close cmd, open it again, run `git --version`

---

## Step 3 – Set up Git (one time only)

- who you are: Git writes this on every commit

### cmd

```bat
git config --global user.name "<your name>"
git config --global user.email "<your-github-email>"
```

- **Note:** use the **same email** as your GitHub account. That is how GitHub knows the commits are yours.

- default branch name

### cmd

```bat
git config --global init.defaultBranch main
```

- **Note:** the first branch used to be called `master`. Since 2020 GitHub (and most companies) use `main`.

- line endings

### cmd

```bat
git config --global core.autocrlf true
```

| System | End of every line | Characters |
|---|---|---|
| Windows | CRLF (Carriage Return + Line Feed) | 2 |
| Linux / Mac | LF (Line Feed) | 1 |

- **Note:** this stops fake "changes" and conflicts caused only by line endings

- editor: Notepad instead of Vim, so you don't get stuck

### cmd

```bat
git config --global core.editor notepad
```

- pull behavior: `git pull` simply merges the new changes

### cmd

```bat
git config --global pull.rebase false
```

- check

### cmd

```bat
git config --global --list
```

- **CHECK:** you see user.name, user.email and init.defaultbranch=main

![git config --global --list](img/git/02-config.png)

---

## Step 4 – Log in to GitHub

- **Note:** no GitHub account yet? Make one first at https://github.com/signup

### cmd

```bat
gh auth login
```

| Question | Answer |
|---|---|
| Where do you use GitHub? | **GitHub.com** |
| How would you like to authenticate? | **Login with a web browser** (not paste a token) |
| Preferred protocol? | **HTTPS** |
| Authenticate Git with your GitHub credentials? | **Yes** |

1. Copy the one-time code shown in cmd (example: ABCD-1234)
2. Press **Enter** -> the browser opens
3. Paste the code -> **Authorize**
4. Enter your authenticator code or the code sent to your email

- **Note:** the browser didn't open? Go to https://github.com/login/device

![gh auth login](img/git/28-auth-login.png)

### cmd

```bat
gh auth status
```

- **CHECK:** Logged in to github.com account &lt;your-username&gt;

![gh auth status](img/git/29-auth-status.png)

---

## Step 5 – Create a repository

### cmd

```bat
cd %USERPROFILE%\Documents
mkdir git-m
cd git-m
git init
```

- look for the hidden .git folder

### cmd

```bat
dir /a
```

- **CHECK:** .git is in the list

![git init and dir /a](img/git/03-init.png)
- **Note:** the .git folder IS the repository. All history lives there. Never delete it.

---

## Step 6 – The suitcase (add and commit)

| Command | Analogy |
|---|---|
| `git add` | put the file in the suitcase (staging) |
| `git commit` | close the suitcase and label it (save point) |

- make a file

### cmd

```bat
echo hello world> README.md
git status
```

- **CHECK:** README.md is **red** = not in the suitcase yet (untracked)

![untracked README.md](img/git/04-untracked.png)

- put it in the suitcase

### cmd

```bat
git add README.md
git status
```

- **CHECK:** README.md is **green** = in the suitcase (staged)

![staged README.md](img/git/05-staged.png)

- take it out again (undo, before the first commit)

### cmd

```bat
git rm --cached README.md
git status
```

- **CHECK:** red again

![git rm --cached](img/git/06-unstage.png)

- put it back and commit

### cmd

```bat
git add README.md
git commit -m "added readme.md"
git log --oneline
```

- **CHECK:** one commit: xxxxxxx added readme.md

![first commit](img/git/07-commit.png)

- change the commit message

### cmd

```bat
git commit --amend -m "Add README file"
git log --oneline
```

- **CHECK:** the message changed

![amend](img/git/08-amend.png)

- delete the commit (first commit only)

### cmd

```bat
git update-ref -d HEAD
git status
```

- **Note:** the file is still in the suitcase (green). Only the commit is gone.

![update-ref](img/git/09-update-ref.png)

- take everything out of the suitcase

### cmd

```bat
git rm --cached -r .
git status
```

- **CHECK:** everything is red again

![unstage all](img/git/10-unstage-all.png)

---

## Step 7 – More changes

### cmd

```bat
echo Hello ebriwan>> README.md
echo print("Hello, Git!")> app.py
git status
```

| Symbol | Meaning |
|---|---|
| `>>` | add a line at the end of the file |
| `>` | replace the whole file |

![more changes](img/git/11-more-changes.png)

- commit
- **Note:** IMPORTANT: main must have at least one commit before you make a branch

### cmd

```bat
git add .
git commit -m "Add README and hello app"
git log --oneline
```

![commit all](img/git/12-commit-all.png)

- try to commit with no changes

### cmd

```bat
git commit -m "test"
```

- **CHECK:** nothing to commit, working tree clean
- **Note:** no changes = nothing new to save

![nothing to commit](img/git/13-nothing.png)

---

## Step 8 – Secrets (.gitignore)

- make a fake password file

### cmd

```bat
echo API_KEY=sk-fake-123> .env
git status
```

- **Note:** .env shows up. Pushed to GitHub, bots can steal a secret like this within minutes.

![.env shows in git status](img/git/14-env.png)

- make a .gitignore

### cmd

```bat
notepad .gitignore
```

- **Note:** Notepad asks to create a new file -> **Yes**
- type this, then Ctrl+S and close Notepad:

```text
# Secrets: passwords, API keys, database login. NEVER push to GitHub
.env

# Python junk: made automatically when a .py file runs
__pycache__/

# Your personal VS Code settings: your team doesn't need them
.vscode/
```

- **Note:** a line starting with # = comment. Git ignores it.
- **Note:** / at the end = folder. Everything inside is ignored too.

![.gitignore in Notepad](img/git/15-gitignore-notepad.png)

| Line | What it is | Why ignore it |
|---|---|---|
| `.env` | secrets file (passwords, API keys) | once pushed, bots can steal it within minutes |
| `__pycache__/` | folder Python makes by itself | junk, rebuilt any time |
| `.vscode/` | personal VS Code settings | your preference, not the project's |

### cmd

```bat
git status
```

- **CHECK:** .env is gone, only .gitignore shows

![.env ignored](img/git/16-ignored.png)
- **Note:** Notepad saved it as .gitignore.txt? Rename it: `ren .gitignore.txt .gitignore`

### cmd

```bat
git add .gitignore
git commit -m "Add .gitignore to hide secrets"
```

![commit .gitignore](img/git/17-commit-gitignore.png)

---

## Step 9 – Branches

### cmd

```bat
git branch
```

- **CHECK:** `* main` (the * = the branch you are on)

- make a new branch

### cmd

```bat
git switch -c feature/about-page
git branch
```

- **CHECK:** `* feature/about-page`

![new branch](img/git/18-branch.png)

- add a file on the branch

### cmd

```bat
echo ^<h1^>About Me^</h1^>> about.html
git add about.html
git commit -m "Add about page"
```

- **Note:** in cmd you need ^ before < and >

![about page commit](img/git/19-about.png)

- switch back and forth, one line at a time (dir /b = file names only)

### cmd

```bat
dir /b
git switch main
dir /b
git switch feature/about-page
dir /b
```

- **CHECK:** about.html disappears on main and comes back on feature/about-page
- **Note:** every branch has its own version of the files

![switching branches](img/git/20-switch.png)

- history of all branches

### cmd

```bat
git log --oneline --graph --all
```

![history of all branches](img/git/21-graph-all.png)

---

## Step 10 – Merge

- fast-forward merge

### cmd

```bat
git switch main
git merge feature/about-page
git branch -d feature/about-page
```

- **CHECK:** "Fast-forward", and about.html is now on main

![fast-forward merge](img/git/22-fast-forward.png)
- **Note:** fast-forward = main didn't change while you worked on the branch, so Git just moves main forward

- merge two branches that both changed

### cmd

```bat
git switch -c feature/contact
echo ^<h1^>Contact^</h1^>> contact.html
git add contact.html
git commit -m "Add contact page"
```

![contact branch](img/git/23-contact.png)

### cmd

```bat
git switch main
echo hello powh>> README.md
git commit -am "Add class credit to README"
```

![change on main](img/git/24-main-change.png)

- **Note:** -am = add + commit in one command (only for files Git already tracks)

### cmd

```bat
git merge feature/contact
```

- **Note:** Notepad opens with the merge message -> save and close

### cmd

```bat
git log --oneline --graph
git branch -d feature/contact
```

- **CHECK:** the graph shows two lines joining (a merge commit)

![merge commit](img/git/25-merge.png)

---

## Step 11 – Remove a file

### cmd

```bat
git rm app.py
git commit -m "Remove app.py"
```

- **Note:** app.py is still in the history. It's just not in the next commits.

![git rm](img/git/26-remove.png)

---

## Step 12 – Upload to GitHub (push)

- **Note:** so far everything is only on your laptop

### cmd

```bat
git remote -v
```

- **CHECK:** nothing prints = not connected to GitHub yet

![no remote yet](img/git/27-remote-empty.png)

### cmd

```bat
gh repo create git-m --public --source=. --remote=origin --push
gh repo view --web
```

![gh repo create](img/git/30-repo-create.png)

![git-m on GitHub](img/git/31-repo-on-github.png)

- **CHECK:** on GitHub you see README.md, about.html, contact.html, .gitignore, and **no .env**

- daily routine: edit -> add -> commit -> push

### cmd

```bat
echo ## Features>> README.md
git add README.md
git commit -m "Add features section"
git push
```

- **CHECK:** refresh the GitHub page: README is updated

![daily push](img/git/32-daily-push.png)

- push a branch

### cmd

```bat
git switch -c feature/styles
echo body { font-family: Arial; }> style.css
git add style.css
git commit -m "Add base stylesheet"
git push -u origin feature/styles
git switch main
```

![push a branch](img/git/33-push-branch.png)

- **CHECK:** feature/styles is in the branch dropdown on GitHub
- **Note:** -u links your local branch to the GitHub branch, so next time plain `git push` works

---

## Step 13 – Clone and pull

- clone: download your seatmate's repo

### cmd

```bat
cd %USERPROFILE%\Documents
gh repo clone <seatmate-username>/git-m seatmate-lab
cd seatmate-lab
git log --oneline
```

- **CHECK:** you see your seatmate's commits

![gh repo clone](img/git/34-clone.png)

- pull: download new changes

### GITHUB (browser)

1. Open README.md in **your own** git-m repo
2. Pencil icon (Edit) -> add a line -> **Commit changes**

### cmd

```bat
cd %USERPROFILE%\Documents\git-m
git pull
type README.md
```

- **CHECK:** the line you added on the website is now on your laptop

![git pull](img/git/35-pull.png)
- **Note:** always `git pull` before you start working

---

## Step 14 – Merge conflict (on purpose)

### cmd

```bat
echo Theme color: blue> config.txt
git add config.txt
git commit -m "Set theme color to blue"
```

### cmd

```bat
git switch -c feature/dark-theme
echo Theme color: black> config.txt
git commit -am "Change theme to black"
```

### cmd

```bat
git switch main
echo Theme color: green> config.txt
git commit -am "Change theme to green"
```

### cmd

```bat
git merge feature/dark-theme
```

- **CHECK:** CONFLICT (content): Merge conflict in config.txt
- **Note:** this is normal, not an error. Both branches changed the same line, so you choose.

![merge conflict](img/git/36-conflict.png)

### cmd

```bat
git status
notepad config.txt
```

![git status during a conflict](img/git/37-conflict-status.png)

- you see:

```text
<<<<<<< HEAD
Theme color: green
=======
Theme color: black
>>>>>>> feature/dark-theme
```

![conflict markers in Notepad](img/git/38-conflict-notepad.png)

| Part | Comes from |
|---|---|
| between `<<<<<<< HEAD` and `=======` | main (where you are) |
| between `=======` and `>>>>>>>` | feature/dark-theme (coming in) |

- keep the final value and **delete every** <<<<<<<, ======= and >>>>>>> line. Example of the final file:

```text
Theme color: black
```

- save and close Notepad

### cmd

```bat
git add config.txt
git commit -m "Resolve theme color conflict"
git log --oneline --graph
git push
```

![conflict resolved and pushed](img/git/39-resolve.png)

- emergency exit (the merge got messy)

### cmd

```bat
git merge --abort
```

- **Note:** goes back to before the merge, as if you never started it

---

## Step 15 – Team collaboration

- **Note:** split into teams: one **TEAM LEAD**, the rest are **MEMBERS**

- create the repo

### TEAM LEAD

```bat
cd %USERPROFILE%\Documents
mkdir class-directory
cd class-directory
git init
echo # Class Directory> README.md
echo # Team Members> TEAM.md
mkdir profiles
echo Profiles go here.> profiles\README.md
git add .
git commit -m "Initial project structure"
gh repo create class-directory --public --source=. --remote=origin --push
```

![team repo created](img/git/40-team-repo.png)

- add members (one command per member)

### TEAM LEAD

```bat
gh api -X PUT repos/<lead-username>/class-directory/collaborators/<member-username>
```

- accept the invite (or open the email from GitHub)

### MEMBERS (browser)

```text
https://github.com/<lead-username>/class-directory/invitations
```

- → **Accept invitation**

- lock main

### TEAM LEAD (GitHub website)

```text
class-directory -> Settings -> Rules -> Rulesets -> New ruleset -> New branch ruleset
```

| Setting | Value |
|---|---|
| Ruleset name | `protect-main` |
| Enforcement status | **Active** |
| Target branches | Add target -> **Include default branch** |
| Require a pull request before merging | on, Required approvals: **1** |
| Block force pushes | on |

- → **Create**
- **Note:** from now on nobody can push straight to main. Every change goes through a Pull Request (PR) with an approval.

- clone and make your branch

### MEMBERS

```bat
cd %USERPROFILE%\Documents
gh repo clone <lead-username>/class-directory
cd class-directory
git switch -c feature/profile-<your-name>
notepad profiles\<your-name>.md
```

- type your name, GitHub username and one fun fact -> save and close

![profile in Notepad](img/git/41b-profile-notepad.png)

- add your name to TEAM.md (everyone edits the same file on purpose, so you get a conflict later)

### MEMBERS

```bat
echo - Juan Dela Cruz>> TEAM.md
git add .
git commit -m "Add <your-name> profile"
git push -u origin feature/profile-<your-name>
gh pr create --base main --title "Add <your-name> profile" --body "Adds my profile"
```

![pull request created](img/git/42-pr-create.png)

- **Note:** replace Juan Dela Cruz with your name

- review a teammate's PR (you can't approve your own)

### EVERYONE

```bat
gh pr list
gh pr diff <number>
gh pr review <number> --approve --body "Looks good"
```

![gh pr list and gh pr diff](img/git/43-pr-list.png)

- **Note:** approving your OWN pull request fails. A teammate has to approve it:

![cannot approve own PR](img/git/44-pr-approve-own.png)

- merge an approved PR

### EVERYONE

```bat
gh pr merge <number> --merge --delete-branch
```

![PR merged](img/git/45-pr-merge.png)

- your PR has a conflict

### MEMBERS

```bat
git switch feature/profile-<your-name>
git pull origin main
notepad TEAM.md
```

- **keep every name**, delete only the <<<<<<<, ======= and >>>>>>> lines -> save and close

### MEMBERS

```bat
git add TEAM.md
git commit -m "Resolve TEAM.md conflict"
git push
```

- **CHECK:** the PR on GitHub no longer shows a conflict and can be merged

- sync when every PR is merged

### EVERYONE

```bat
git switch main
git pull
git log --oneline --graph
dir profiles
```

- **CHECK:** every teammate's profile is in profiles

![sync after merge](img/git/46-sync.png)

---

## Step 16 – Undo

- undo something already pushed (safe for the team)

### cmd

```bat
cd %USERPROFILE%\Documents\git-m
echo BROKEN CODE> README.md
git commit -am "Update README (oops)"
git push
git revert HEAD
git push
type README.md
```

- **Note:** Notepad opens with the revert message -> save and close
- **CHECK:** README is back to what it was

![git revert](img/git/47-revert.png)
- **Note:** revert = a NEW commit that undoes the old one. History is kept, so it's safe even after teammates pulled.

- put unfinished work aside (stash)

### cmd

```bat
echo work in progress>> README.md
git stash
git status
```

- **CHECK:** nothing to commit = your changes are set aside

### cmd

```bat
git stash pop
git status
```

- **CHECK:** your changes are back

![git stash](img/git/48-stash.png)

---

## Step 17 – Release a version (tag)

### cmd

```bat
git tag -a v1.0.0 -m "First stable release"
git push origin v1.0.0
gh release create v1.0.0 --title "v1.0.0" --notes "First release"
```

- **CHECK:** GitHub shows Releases -> v1.0.0

![tag and release](img/git/49-release.png)

| Part | When to raise it | Example |
|---|---|---|
| MAJOR | big change that can break the old version | 2.0.0 |
| MINOR | new feature | 1.1.0 |
| PATCH | bug fix | 1.0.1 |

---

## Cheat sheet

| You want to… | Command |
|---|---|
| see what changed | `git status` |
| put in the suitcase | `git add <file>` or `git add .` |
| save (commit) | `git commit -m "message"` |
| see history | `git log --oneline --graph` |
| make and switch to a branch | `git switch -c <branch>` |
| switch branch | `git switch <branch>` |
| merge into the current branch | `git merge <branch>` |
| upload to GitHub | `git push` |
| download new changes | `git pull` |
| download a whole repo | `gh repo clone <user>/<repo>` |
| get out of a conflict | `git merge --abort` |
| undo something already pushed | `git revert HEAD` |
| put changes aside | `git stash` / `git stash pop` |

---

## Self-check

| Question | Answer |
|---|---|
| Which works offline: Git or GitHub? | **Git** |
| add or commit: which one saves? | **commit** |
| commit or push: which one uploads? | **push** |
| Emergency exit from a conflict? | **git merge --abort** |
| A mistake is already pushed: reset or revert? | **revert** |

---

## Troubleshooting

| Problem | Fix |
|---|---|
| 'git' / 'gh' is not recognized | Close and reopen cmd. Still there? Restart the PC. |
| Author identity unknown | Step 3 isn't done: set user.name and user.email |
| Stuck in an editor that isn't Notepad (Vim) | Press Esc, type `:wq`, press Enter. Then `git config --global core.editor notepad` |
| fatal: not a git repository | Wrong folder. `cd` into the repo (the folder with .git). |
| error: pathspec ... did not match | File or branch name is misspelled. Check with `dir` or `git branch`. |
| .env still shows in git status | Notepad saved .gitignore.txt. Rename: `ren .gitignore.txt .gitignore` |
| git push rejected ... (fetch first) | GitHub has newer changes. `git pull`, then `git push` |
| git push rejected ... protected branch | You can't push straight to main. Use a branch and a PR (Step 15). |
| gh: To get started ... run gh auth login | Log in first: Step 4 |
| gh auth login: "Failed opening a web browser" | Open https://github.com/login/device yourself and paste the one-time code |
| error connecting to api.github.com / Could not resolve host: github.com | Internet dropped. Check the connection and run the same command again. |
| Can not approve your own pull request | Correct. A teammate has to approve it. |
