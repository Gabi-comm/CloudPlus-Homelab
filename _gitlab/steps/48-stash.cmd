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
@cd /d "C:\Users\Administrator\Documents\git-m"
@cls
@echo.
@echo %CD%^>echo work in progress^>^> README.md
@echo work in progress>> README.md
@echo.
@echo %CD%^>git stash
@git stash
@echo.
@echo %CD%^>git status
@git status
@echo.
@echo %CD%^>git stash pop
@git stash pop
@echo.
@echo %CD%^>git status
@git status
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\48-stash.done"
@pause >nul
