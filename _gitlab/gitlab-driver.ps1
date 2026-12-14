param([string]$Part = 'A')
# Runs the git-lab.md commands in real cmd windows and saves a PNG of each window to img\git.
# Uses its OWN git and gh config (lab.gitconfig, gh\), so your normal Git/GitHub settings are not touched.
$ErrorActionPreference = 'Continue'
$Lab   = Split-Path -Parent $MyInvocation.MyCommand.Path
$Repo  = Split-Path -Parent $Lab
$Img   = Join-Path $Repo 'img\git'
$Docs  = [Environment]::GetFolderPath('MyDocuments')
$Log   = Join-Path $Lab "log-$Part.txt"
New-Item -ItemType Directory -Force $Img, "$Lab\steps", "$Lab\frames" | Out-Null
"start $Part $(Get-Date)" | Set-Content $Log
function L($m) { $m | Add-Content $Log }

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text; using System.Collections.Generic;
public class W {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EP cb, IntPtr p);
  [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int s);
  public delegate bool EP(IntPtr h, IntPtr p);
  public struct RECT { public int L, T, R, B; }
  public static IntPtr Find(string t) { IntPtr f = IntPtr.Zero;
    EnumWindows((h, p) => { if (IsWindowVisible(h)) { var sb = new StringBuilder(512); GetWindowText(h, sb, 512);
      if (sb.ToString().Contains(t)) { f = h; return false; } } return true; }, IntPtr.Zero); return f; }
}
"@
[void][W]::SetProcessDPIAware()
function Shot($title, $out) {
  $h = [W]::Find($title); if ($h -eq [IntPtr]::Zero) { L "  no window '$title'"; return $false }
  $r = New-Object W+RECT; [void][W]::GetWindowRect($h, [ref]$r)
  $f = New-Object W+RECT; [void][W]::DwmGetWindowAttribute($h, 9, [ref]$f, 16)
  $w = $r.R - $r.L; $hh = $r.B - $r.T
  $bmp = New-Object Drawing.Bitmap $w, $hh; $g = [Drawing.Graphics]::FromImage($bmp); $dc = $g.GetHdc()
  [void][W]::PrintWindow($h, $dc, 2); $g.ReleaseHdc($dc); $g.Dispose()
  $cx = $f.L - $r.L; $cy = $f.T - $r.T; $cw = $f.R - $f.L; $ch = $f.B - $f.T
  if ($cw -gt 0 -and $ch -gt 0 -and $cx -ge 0 -and $cy -ge 0 -and ($cx+$cw) -le $w -and ($cy+$ch) -le $hh) {
    $bmp = $bmp.Clone((New-Object Drawing.Rectangle $cx, $cy, $cw, $ch), $bmp.PixelFormat) }
  $bmp.Save($out, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose(); L "  saved $out"; return $true
}

# lab-only config so the real global settings stay as they are
$env:GIT_CONFIG_GLOBAL = Join-Path $Lab 'lab.gitconfig'
$env:GH_CONFIG_DIR     = Join-Path $Lab 'gh'
$Env = @"
@set "GIT_CONFIG_GLOBAL=$($env:GIT_CONFIG_GLOBAL)"
@set "GH_CONFIG_DIR=$($env:GH_CONFIG_DIR)"
@set "GIT_EDITOR=true"
@set "GIT_MERGE_AUTOEDIT=no"
@set "GH_PAGER=cat"
@set "GIT_PAGER=cat"
@set "PAGER=cat"
"@

$n = 0
function Step($name, $dir, [string[]]$cmds, [string[]]$hidden = @(), $rows = 32, [switch]$NoShot) {
  $script:n++
  $file = Join-Path $Lab "steps\$name.cmd"; $mark = Join-Path $Lab "steps\$name.done"
  Remove-Item $mark -ErrorAction SilentlyContinue
  # show each command exactly as typed (cmd's own echo rewrites "> file" as " 1>file"), then run it
  $shown = foreach ($c in $cmds) { '@echo.'; '@echo %CD%^>' + ($c -replace '([\^&|<>])', '^$1'); '@' + $c }
  $body = @('@echo off', '@title GITLAB-SHOT', "@mode con: cols=100 lines=$rows", $Env) + $hidden +
          @("@cd /d `"$dir`"", '@cls') + $shown +
          @('@echo.', "@echo done> `"$mark`"", '@pause >nul')
  # cmd needs the ANSI code page; plain ASCII content anyway
  [IO.File]::WriteAllLines($file, $body, [Text.Encoding]::ASCII)
  L "step $name"
  $p = Start-Process conhost.exe -ArgumentList "cmd.exe /c `"$file`"" -PassThru
  $t = 0; while (-not (Test-Path $mark) -and $t -lt 600) { Start-Sleep -Milliseconds 500; $t++ }
  Start-Sleep -Milliseconds 900
  if (-not $NoShot) { [void](Shot 'GITLAB-SHOT' (Join-Path $Img "$name.png")) }
  Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
  Get-CimInstance Win32_Process -Filter "Name='cmd.exe'" | Where-Object { $_.CommandLine -like "*$file*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Start-Sleep -Milliseconds 400
}
function NotepadShot($file, $name) {
  $p = Start-Process notepad.exe -ArgumentList "`"$file`"" -PassThru
  Start-Sleep -Seconds 3
  [void](Shot ((Split-Path $file -Leaf)) (Join-Path $Img "$name.png"))
  Get-Process notepad -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -like "*$(Split-Path $file -Leaf)*" } | Stop-Process -Force -ErrorAction SilentlyContinue
}

$GM = Join-Path $Docs 'git-m'
L "git: $(Get-Command git -ErrorAction SilentlyContinue | % Source)"
L "gh : $(Get-Command gh -ErrorAction SilentlyContinue | % Source)"
L "docs: $Docs  git-m exists: $(Test-Path $GM)"

if ($Part -eq 'A') {
  if (-not (Get-Command git -ErrorAction SilentlyContinue) -or -not (Get-Command gh -ErrorAction SilentlyContinue)) { L 'STOP: git or gh missing'; exit }
  if (Test-Path $GM) {
    # only remove a git-m that this lab made earlier (all commits by the lab user)
    $authors = & git -C $GM log --all --format=%an 2>$null | Sort-Object -Unique
    if ($authors -and ($authors | Where-Object { $_ -ne 'Juan Dela Cruz' }).Count -eq 0) { Remove-Item -Recurse -Force $GM; L 'removed old lab git-m' }
    else { L 'STOP: Documents\git-m already exists'; exit }
  }
  Remove-Item $env:GIT_CONFIG_GLOBAL -ErrorAction SilentlyContinue
  Step '01-versions' $Docs @('gh --version', 'git --version')
  Step '02-config' $Docs @('git config --global user.name "Juan Dela Cruz"', 'git config --global user.email "juan.delacruz@example.com"',
    'git config --global init.defaultBranch main', 'git config --global core.autocrlf true', 'git config --global core.editor notepad',
    'git config --global pull.rebase false', 'git config --global --list') -rows 36
  Step '03-init' $Docs @('mkdir git-m', 'cd git-m', 'git init', 'dir /a')
  Step '04-untracked' $GM @('echo hello world> README.md', 'git status')
  Step '05-staged' $GM @('git add README.md', 'git status')
  Step '06-unstage' $GM @('git rm --cached README.md', 'git status')
  Step '07-commit' $GM @('git add README.md', 'git commit -m "added readme.md"', 'git log --oneline')
  Step '08-amend' $GM @('git commit --amend -m "Add README file"', 'git log --oneline')
  Step '09-update-ref' $GM @('git update-ref -d HEAD', 'git status')
  Step '10-unstage-all' $GM @('git rm --cached -r .', 'git status')
  Step '11-more-changes' $GM @('echo Hello ebriwan>> README.md', 'echo print("Hello, Git!")> app.py', 'git status')
  Step '12-commit-all' $GM @('git add .', 'git commit -m "Add README and hello app"', 'git log --oneline')
  Step '13-nothing' $GM @('git commit -m "test"')
  Step '14-env' $GM @('echo API_KEY=sk-fake-123> .env', 'git status')
  $gi = "# Secrets: passwords, API keys, database login. NEVER push to GitHub`r`n.env`r`n`r`n# Python junk: made automatically when a .py file runs`r`n__pycache__/`r`n`r`n# Your personal VS Code settings: your team doesn't need them`r`n.vscode/`r`n"
  [IO.File]::WriteAllText((Join-Path $GM '.gitignore'), $gi)
  NotepadShot (Join-Path $GM '.gitignore') '15-gitignore-notepad'
  Step '16-ignored' $GM @('git status')
  Step '17-commit-gitignore' $GM @('git add .gitignore', 'git commit -m "Add .gitignore to hide secrets"')
  Step '18-branch' $GM @('git branch', 'git switch -c feature/about-page', 'git branch')
  Step '19-about' $GM @('echo ^<h1^>About Me^</h1^>> about.html', 'git add about.html', 'git commit -m "Add about page"')
  Step '20-switch' $GM @('dir /b', 'git switch main', 'dir /b', 'git switch feature/about-page', 'dir /b') -rows 40
  Step '21-graph-all' $GM @('git log --oneline --graph --all')
  Step '22-fast-forward' $GM @('git switch main', 'git merge feature/about-page', 'git branch -d feature/about-page')
  Step '23-contact' $GM @('git switch -c feature/contact', 'echo ^<h1^>Contact^</h1^>> contact.html', 'git add contact.html', 'git commit -m "Add contact page"')
  Step '24-main-change' $GM @('git switch main', 'echo hello powh>> README.md', 'git commit -am "Add class credit to README"')
  Step '25-merge' $GM @('git merge feature/contact', 'git log --oneline --graph', 'git branch -d feature/contact') -rows 36
  Step '26-remove' $GM @('git rm app.py', 'git commit -m "Remove app.py"')
  Step '27-remote-empty' $GM @('git remote -v')
  L 'PART A DONE'
}

if ($Part -eq 'B') {
  # 1. login: the user answers the questions in this window
  $f = Join-Path $Lab 'steps\login.cmd'; $mark = Join-Path $Lab 'steps\login.done'; Remove-Item $mark -ErrorAction SilentlyContinue
  [IO.File]::WriteAllLines($f, @('@echo off', '@title GITLAB-SHOT', '@mode con: cols=100 lines=32', $Env, "@cd /d `"$Docs`"", '@cls', '@prompt $P$G', '@echo on', 'gh auth login', '@echo off', "@echo done> `"$mark`"", '@echo.', '@echo  ==== Login finished. Leave this window open, the lab continues by itself. ====', '@timeout /t 4 >nul'), [Text.Encoding]::ASCII)
  $p = Start-Process conhost.exe -ArgumentList "cmd.exe /c `"$f`"" -PassThru
  $i = 0
  while (-not (Test-Path $mark) -and $i -lt 900) { Start-Sleep -Seconds 2; $i++; [void](Shot 'GITLAB-SHOT' (Join-Path $Lab ("frames\login-{0:D4}.png" -f $i))) }
  Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
  if (-not (Test-Path $mark)) { L 'STOP: login not finished'; exit }
  Step '29-auth-status' $Docs @('gh auth status')
  $user = (& gh api user -q .login) 2>$null; L "gh user: $user"
  if (-not $user) { L 'STOP: not logged in'; exit }
  $H = @("@for /f %%u in ('gh api user -q .login') do @set GHUSER=%%u")
  Step '30-repo-create' $GM @('git remote -v', 'gh repo create git-m --public --source=. --remote=origin --push', 'git remote -v') -rows 36
  Start-Process "https://github.com/$user/git-m"; Start-Sleep 8
  [void](Shot 'git-m' (Join-Path $Img '31-repo-on-github.png'))
  Step '32-daily-push' $GM @('echo ## Features>> README.md', 'git add README.md', 'git commit -m "Add features section"', 'git push')
  Step '33-push-branch' $GM @('git switch -c feature/styles', 'echo body { font-family: Arial; }> style.css', 'git add style.css', 'git commit -m "Add base stylesheet"', 'git push -u origin feature/styles', 'git switch main') -rows 40
  Step '34-clone' $Docs @("gh repo clone $user/git-m seatmate-lab", 'cd seatmate-lab', 'git log --oneline')
  # simulate the website edit from the clone (hidden), then pull in git-m
  Step 'x-web-edit' (Join-Path $Docs 'seatmate-lab') @('echo Edited on the GitHub website>> README.md', 'git commit -qam "Update README.md"', 'git push -q') -NoShot
  Step '35-pull' $GM @('git pull', 'type README.md')
  Step '36-conflict' $GM @('echo Theme color: blue> config.txt', 'git add config.txt', 'git commit -m "Set theme color to blue"',
    'git switch -c feature/dark-theme', 'echo Theme color: black> config.txt', 'git commit -am "Change theme to black"',
    'git switch main', 'echo Theme color: green> config.txt', 'git commit -am "Change theme to green"', 'git merge feature/dark-theme') -rows 48
  Step '37-conflict-status' $GM @('git status')
  NotepadShot (Join-Path $GM 'config.txt') '38-conflict-notepad'
  [IO.File]::WriteAllText((Join-Path $GM 'config.txt'), "Theme color: black`r`n")
  Step '39-resolve' $GM @('git add config.txt', 'git commit -m "Resolve theme color conflict"', 'git log --oneline --graph', 'git push') -rows 44
  $CD = Join-Path $Docs 'class-directory'
  Step '40-team-repo' $Docs @('mkdir class-directory', 'cd class-directory', 'git init', 'echo # Class Directory> README.md', 'echo # Team Members> TEAM.md',
    'mkdir profiles', 'echo Profiles go here.> profiles\README.md', 'git add .', 'git commit -m "Initial project structure"',
    'gh repo create class-directory --public --source=. --remote=origin --push') -rows 48
  [IO.File]::WriteAllText((Join-Path $Lab 'juan.md'), "# Juan Dela Cruz`r`n`r`n- GitHub: @$user`r`n- Fun fact: I can solve a Rubik's cube in 2 minutes`r`n")
  Step '41-member-branch' $CD @('git switch -c feature/profile-juan') -rows 20
  Copy-Item (Join-Path $Lab 'juan.md') (Join-Path $CD 'profiles\juan.md') -Force
  NotepadShot (Join-Path $CD 'profiles\juan.md') '41b-profile-notepad'
  Step '42-pr-create' $CD @('echo - Juan Dela Cruz>> TEAM.md', 'git add .', 'git commit -m "Add juan profile"', 'git push -u origin feature/profile-juan',
    'gh pr create --base main --title "Add juan profile" --body "Adds my profile"') -rows 44
  Step '43-pr-list' $CD @('gh pr list', 'gh pr diff 1') -rows 44
  Step '44-pr-approve-own' $CD @('gh pr review 1 --approve --body "Looks good"')
  Step '45-pr-merge' $CD @('gh pr merge 1 --merge --delete-branch')
  Step '46-sync' $CD @('git switch main', 'git pull', 'git log --oneline --graph', 'dir profiles') -rows 44
  Step '47-revert' $GM @('echo BROKEN CODE> README.md', 'git commit -am "Update README (oops)"', 'git push', 'git revert HEAD', 'git push', 'type README.md') -rows 48
  Step '48-stash' $GM @('echo work in progress>> README.md', 'git stash', 'git status', 'git stash pop', 'git status') -rows 44
  Step '49-release' $GM @('git tag -a v1.0.0 -m "First stable release"', 'git push origin v1.0.0', 'gh release create v1.0.0 --title "v1.0.0" --notes "First release"')
  L 'PART B DONE'
}

if ($Part -eq 'C') {
  # redo the steps that hit a network error in part B
  $CD = Join-Path $Docs 'class-directory'
  Step '43-pr-list' $CD @('gh pr list', 'gh pr diff 1') -rows 44
  Step '44-pr-approve-own' $CD @('gh pr review 1 --approve --body "Looks good"')
  Step '45-pr-merge' $CD @('gh pr merge 1 --merge --delete-branch')
  Step '46-sync' $CD @('git switch main', 'git pull', 'git log --oneline --graph', 'dir profiles') -rows 44
  Step '47-revert' $GM @('echo BROKEN CODE> README.md', 'git commit -am "Update README (oops)"', 'git push', 'git revert HEAD', 'git push', 'type README.md') -rows 48
  Step '48-stash' $GM @('echo work in progress>> README.md', 'git stash', 'git status', 'git stash pop', 'git status') -rows 44
  Step 'x-cleanup' $GM @('git checkout -- README.md') -NoShot
  L 'PART C DONE'
}

if ($Part -eq 'D') {
  # screenshot of the repo page on GitHub (Chrome if installed, else the default browser)
  $chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
  $url = 'https://github.com/Gabi-comm/git-m'
  if ($chrome) { Start-Process $chrome -ArgumentList '--new-window', '--window-size=1366,900', $url; L "chrome: $chrome" } else { Start-Process $url; L 'default browser' }
  Start-Sleep -Seconds 10
  [void](Shot 'Gabi-comm/git-m' (Join-Path $Img '31-repo-on-github.png'))
  L 'PART D DONE'
}
