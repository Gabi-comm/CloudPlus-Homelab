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
@echo %CD%^>git switch -c feature/styles
@git switch -c feature/styles
@echo.
@echo %CD%^>echo body { font-family: Arial; }^> style.css
@echo body { font-family: Arial; }> style.css
@echo.
@echo %CD%^>git add style.css
@git add style.css
@echo.
@echo %CD%^>git commit -m "Add base stylesheet"
@git commit -m "Add base stylesheet"
@echo.
@echo %CD%^>git push -u origin feature/styles
@git push -u origin feature/styles
@echo.
@echo %CD%^>git switch main
@git switch main
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\33-push-branch.done"
@pause >nul
