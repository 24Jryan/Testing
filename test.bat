@echo off
echo Hello World from Windows Batch! > "%USERPROFILE%\Desktop\hid_test.txt"
start notepad.exe "%USERPROFILE%\Desktop\hid_test.txt"
