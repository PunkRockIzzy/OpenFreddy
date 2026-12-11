@echo off
for /r %%F in (*.png) do (
    echo Deleting: %%F
    del "%%F"
)
echo Done.
pause