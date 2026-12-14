@echo off
@title GITLAB-SHOT
@mode con: cols=100 lines=36
@set "GIT_CONFIG_GLOBAL=C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\lab.gitconfig"
@set "GH_CONFIG_DIR=C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\gh"
@set "GIT_EDITOR=true"
@set "GIT_MERGE_AUTOEDIT=no"
@set "GH_PAGER=cat"
@set "GIT_PAGER=cat"
@set "PAGER=cat"
@cd /d "C:\Users\Administrator\Documents\git-m"
@cls
@echo.
@echo %CD%^>git remote -v
@git remote -v
@echo.
@echo %CD%^>gh repo create git-m --public --source=. --remote=origin --push
@gh repo create git-m --public --source=. --remote=origin --push
@echo.
@echo %CD%^>git remote -v
@git remote -v
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\30-repo-create.done"
@pause >nul
