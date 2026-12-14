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
@cd /d "C:\Users\Administrator\Documents"
@cls
@echo.
@echo %CD%^>gh repo clone Gabi-comm/git-m seatmate-lab
@gh repo clone Gabi-comm/git-m seatmate-lab
@echo.
@echo %CD%^>cd seatmate-lab
@cd seatmate-lab
@echo.
@echo %CD%^>git log --oneline
@git log --oneline
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\34-clone.done"
@pause >nul
