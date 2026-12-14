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
@echo %CD%^>git switch -c feature/contact
@git switch -c feature/contact
@echo.
@echo %CD%^>echo ^^^<h1^^^>Contact^^^</h1^^^>^> contact.html
@echo ^<h1^>Contact^</h1^>> contact.html
@echo.
@echo %CD%^>git add contact.html
@git add contact.html
@echo.
@echo %CD%^>git commit -m "Add contact page"
@git commit -m "Add contact page"
@echo.
@echo done> "C:\Users\Administrator\Downloads\CLOUDPLUS-Documentation-Homelab\_gitlab\steps\23-contact.done"
@pause >nul
