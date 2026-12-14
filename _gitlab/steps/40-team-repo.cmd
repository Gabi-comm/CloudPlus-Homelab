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
@cd /d "C:\Users\Administrator\Documents"
@cls
@echo.
@echo %CD%^>mkdir class-directory
@mkdir class-directory
@echo.
@echo %CD%^>cd class-directory
@cd class-directory
@echo.
@echo %CD%^>git init
@git init
@echo.
@echo %CD%^>echo # Class Directory^> README.md
@echo # Class Directory> README.md
@echo.
@echo %CD%^>echo # Team Members^> TEAM.md
@echo # Team Members> TEAM.md
@echo.
@echo %CD%^>mkdir profiles
@mkdir profiles
@echo.
@echo %CD%^>echo Profiles go here.^> profiles\README.md
@echo Profiles go here.> profiles\README.md
@echo.
@echo %CD%^>git add .
@git add .
@echo.
@echo %CD%^>git commit -m "Initial project structure"
@git commit -m "Initial project structure"
@echo.
@echo %CD%^>gh repo create class-directory --public --source=. --remote=origin --push
@gh repo create class-directory --public --source=. --remote=origin --push
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\40-team-repo.done"
@pause >nul
