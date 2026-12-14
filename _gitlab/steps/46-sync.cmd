@echo off
@title GITLAB-SHOT
@mode con: cols=100 lines=44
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
@echo %CD%^>git switch main
@git switch main
@echo.
@echo %CD%^>git pull
@git pull
@echo.
@echo %CD%^>git log --oneline --graph
@git log --oneline --graph
@echo.
@echo %CD%^>dir profiles
@dir profiles
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\46-sync.done"
@pause >nul
