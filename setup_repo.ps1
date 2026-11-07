$git = "C:\Users\aneja\.gemini\antigravity\git\cmd\git.exe"
Set-Location "C:\Users\aneja\OneDrive\Desktop\scroll-project"

if (!(Test-Path ".git")) {
    & $git init
}

& $git config user.name "lavean0087"
& $git config user.email "lavean0087@users.noreply.github.com"
& $git branch -M main
& $git add .
& $git commit -m "Initial commit: Lavean Aneja Portfolio with interactive video showcase and scroll animation"

$remotes = & $git remote
if ($remotes -contains "origin") {
    & $git remote set-url origin https://github.com/lavean0087/Lavean-Aneja.git
} else {
    & $git remote add origin https://github.com/lavean0087/Lavean-Aneja.git
}

Write-Host "Local commit ready:"
& $git log -1 --stat
