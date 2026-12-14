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
@echo %CD%^>git tag -a v1.0.0 -m "First stable release"
@git tag -a v1.0.0 -m "First stable release"
@echo.
@echo %CD%^>git push origin v1.0.0
@git push origin v1.0.0
@echo.
@echo %CD%^>gh release create v1.0.0 --title "v1.0.0" --notes "First release"
@gh release create v1.0.0 --title "v1.0.0" --notes "First release"
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\49-release.done"
@pause >nul
