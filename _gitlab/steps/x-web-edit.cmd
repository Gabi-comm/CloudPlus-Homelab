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
@cd /d "C:\Users\Administrator\Documents\seatmate-lab"
@cls
@echo.
@echo %CD%^>echo Edited on the GitHub website^>^> README.md
@echo Edited on the GitHub website>> README.md
@echo.
@echo %CD%^>git commit -qam "Update README.md"
@git commit -qam "Update README.md"
@echo.
@echo %CD%^>git push -q
@git push -q
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\x-web-edit.done"
@pause >nul
