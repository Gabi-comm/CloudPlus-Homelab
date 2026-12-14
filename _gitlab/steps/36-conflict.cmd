@echo off
@title GITLAB-SHOT
@mode con: cols=100 lines=48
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
@echo %CD%^>echo Theme color: blue^> config.txt
@echo Theme color: blue> config.txt
@echo.
@echo %CD%^>git add config.txt
@git add config.txt
@echo.
@echo %CD%^>git commit -m "Set theme color to blue"
@git commit -m "Set theme color to blue"
@echo.
@echo %CD%^>git switch -c feature/dark-theme
@git switch -c feature/dark-theme
@echo.
@echo %CD%^>echo Theme color: black^> config.txt
@echo Theme color: black> config.txt
@echo.
@echo %CD%^>git commit -am "Change theme to black"
@git commit -am "Change theme to black"
@echo.
@echo %CD%^>git switch main
@git switch main
@echo.
@echo %CD%^>echo Theme color: green^> config.txt
@echo Theme color: green> config.txt
@echo.
@echo %CD%^>git commit -am "Change theme to green"
@git commit -am "Change theme to green"
@echo.
@echo %CD%^>git merge feature/dark-theme
@git merge feature/dark-theme
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\36-conflict.done"
@pause >nul
