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
@cd /d "C:\Users\Administrator\Documents\git-m"
@cls
@echo.
@echo %CD%^>echo Hello ebriwan^>^> README.md
@echo Hello ebriwan>> README.md
@echo.
@echo %CD%^>echo print("Hello, Git!")^> app.py
@echo print("Hello, Git!")> app.py
@echo.
@echo %CD%^>git status
@git status
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\11-more-changes.done"
@pause >nul
