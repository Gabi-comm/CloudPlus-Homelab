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
@cd /d "C:\Users\Administrator\Documents"
@cls
@echo.
@echo %CD%^>git config --global user.name "Juan Dela Cruz"
@git config --global user.name "Juan Dela Cruz"
@echo.
@echo %CD%^>git config --global user.email "juan.delacruz@example.com"
@git config --global user.email "juan.delacruz@example.com"
@echo.
@echo %CD%^>git config --global init.defaultBranch main
@git config --global init.defaultBranch main
@echo.
@echo %CD%^>git config --global core.autocrlf true
@git config --global core.autocrlf true
@echo.
@echo %CD%^>git config --global core.editor notepad
@git config --global core.editor notepad
@echo.
@echo %CD%^>git config --global pull.rebase false
@git config --global pull.rebase false
@echo.
@echo %CD%^>git config --global --list
@git config --global --list
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\02-config.done"
@pause >nul
