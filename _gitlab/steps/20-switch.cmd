@echo off
@title GITLAB-SHOT
@mode con: cols=100 lines=40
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
@echo %CD%^>dir /b
@dir /b
@echo.
@echo %CD%^>git switch main
@git switch main
@echo.
@echo %CD%^>dir /b
@dir /b
@echo.
@echo %CD%^>git switch feature/about-page
@git switch feature/about-page
@echo.
@echo %CD%^>dir /b
@dir /b
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\20-switch.done"
@pause >nul
