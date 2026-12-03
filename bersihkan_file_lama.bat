@echo off
echo ========================================================
echo  Membersihkan file sisa project lama (media_pembelajaran_kuis)
echo ========================================================

if exist "lib\widgets" rmdir /s /q "lib\widgets"
if exist "lib\core" rmdir /s /q "lib\core"
if exist "lib\data" rmdir /s /q "lib\data"
if exist "lib\features" rmdir /s /q "lib\features"
if exist "lib\pages" rmdir /s /q "lib\pages"
if exist "lib\routes" rmdir /s /q "lib\routes"
if exist "lib\services" rmdir /s /q "lib\services"
if exist "lib\utils" rmdir /s /q "lib\utils"
if exist "lib\views" rmdir /s /q "lib\views"

if exist "test\api_mock_unit_test.dart" del /f /q "test\api_mock_unit_test.dart"
if exist "test\profile_and_db_test.dart" del /f /q "test\profile_and_db_test.dart"
if exist "test\question_search_test.dart" del /f /q "test\question_search_test.dart"
if exist "test\quiz_provider_test.dart" del /f /q "test\quiz_provider_test.dart"
if exist "test\study_provider_test.dart" del /f /q "test\study_provider_test.dart"
if exist "test\user_isolation_and_auth_test.dart" del /f /q "test\user_isolation_and_auth_test.dart"

echo Menjalankan flutter pub get dan flutter analyze...
call flutter pub get
call flutter analyze
pause
