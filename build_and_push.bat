call flutter analyze
if %errorlevel% neq 0 exit /b %errorlevel%

call flutter build apk --debug
if %errorlevel% neq 0 exit /b %errorlevel%

call flutter build apk --release
if %errorlevel% neq 0 exit /b %errorlevel%

call git add .
call git commit -m "Fix navigation and add form flows"
call git push
