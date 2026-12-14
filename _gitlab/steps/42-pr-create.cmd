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
@echo %CD%^>echo - Juan Dela Cruz^>^> TEAM.md
@echo - Juan Dela Cruz>> TEAM.md
@echo.
@echo %CD%^>git add .
@git add .
@echo.
@echo %CD%^>git commit -m "Add juan profile"
@git commit -m "Add juan profile"
@echo.
@echo %CD%^>git push -u origin feature/profile-juan
@git push -u origin feature/profile-juan
@echo.
@echo %CD%^>gh pr create --base main --title "Add juan profile" --body "Adds my profile"
@gh pr create --base main --title "Add juan profile" --body "Adds my profile"
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\42-pr-create.done"
@pause >nul
