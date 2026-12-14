@echo off
@title GITLAB-SHOT
@mode con: cols=100 lines=32
@set "GIT_CONFIG_GLOBAL=C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\lab.gitconfig"
@set "GH_CONFIG_DIR=C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\gh"
@set "GIT_EDITOR=true"
@set "GIT_MERGE_AUTOEDIT=no"
@set "GH_PAGER=cat"
@set "GIT_PAGER=cat"
@set "PAGER=cat"
@cd /d "C:\Users\Administrator\Documents\class-directory"
@cls
@echo.
@echo %CD%^>gh pr review 1 --approve --body "Looks good"
@gh pr review 1 --approve --body "Looks good"
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\44-pr-approve-own.done"
@pause >nul
