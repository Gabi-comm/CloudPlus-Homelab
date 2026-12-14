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
@echo %CD%^>echo ## Features^>^> README.md
@echo ## Features>> README.md
@echo.
@echo %CD%^>git add README.md
@git add README.md
@echo.
@echo %CD%^>git commit -m "Add features section"
@git commit -m "Add features section"
@echo.
@echo %CD%^>git push
@git push
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\32-daily-push.done"
@pause >nul
