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
@echo %CD%^>git add config.txt
@git add config.txt
@echo.
@echo %CD%^>git commit -m "Resolve theme color conflict"
@git commit -m "Resolve theme color conflict"
@echo.
@echo %CD%^>git log --oneline --graph
@git log --oneline --graph
@echo.
@echo %CD%^>git push
@git push
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\39-resolve.done"
@pause >nul
