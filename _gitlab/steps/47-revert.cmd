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
@echo %CD%^>echo BROKEN CODE^> README.md
@echo BROKEN CODE> README.md
@echo.
@echo %CD%^>git commit -am "Update README (oops)"
@git commit -am "Update README (oops)"
@echo.
@echo %CD%^>git push
@git push
@echo.
@echo %CD%^>git revert HEAD
@git revert HEAD
@echo.
@echo %CD%^>git push
@git push
@echo.
@echo %CD%^>type README.md
@type README.md
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\47-revert.done"
@pause >nul
