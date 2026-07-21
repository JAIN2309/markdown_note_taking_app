# deploy.ps1
# PowerShell Deployment Script for Markdown Note-Taking App

$ErrorActionPreference = "Stop"

# Configuration
$GitHubUser = "JAIN2309"
$RepoName = "markdown_note_taking_app"
$ProjectDir = "C:\sem-9\markdown_note_taking_app"

Write-Host "==============================================" -ForegroundColor Cyan
Write-Host "Deploying Markdown Note App to GitHub & Pages" -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan

# Load credentials from local untracked file or environment variable
$PAT = $null
if (Test-Path "$ProjectDir\deploy_credentials.ps1") {
    . "$ProjectDir\deploy_credentials.ps1"
}
if (-not $PAT) {
    $PAT = $env:GITHUB_TOKEN
}
if (-not $PAT) {
    Write-Error "GitHub Personal Access Token (PAT) not found. Please set $env:GITHUB_TOKEN or create a local deploy_credentials.ps1 file."
}

# 1. Initialize Local Git Repository if not present
Set-Location $ProjectDir
if (-not (Test-Path ".git")) {
    Write-Host "[*] Initializing local git repository..." -ForegroundColor Yellow
    git init -b main
    git config user.name "JAIN2309"
    git config user.email "jain.git@example.com"
} else {
    Write-Host "[*] Git repository already initialized." -ForegroundColor Green
}

# 2. Stage and Commit Files
Write-Host "[*] Staging files..." -ForegroundColor Yellow
git add .
try {
    $commitOut = git commit -m "Initial commit: Markdown Notes App in Flutter MVVM" 2>&1
    Write-Host "[*] Committed changes." -ForegroundColor Green
} catch {
    Write-Host "[*] Nothing new to commit." -ForegroundColor Green
}

# 3. Create Remote GitHub Repository via REST API if it doesn't exist
Write-Host "[*] Checking if repository $GitHubUser/$RepoName exists on GitHub..." -ForegroundColor Yellow
$headers = @{
    "Authorization" = "token $PAT"
    "Accept"        = "application/vnd.github.v3+json"
    "User-Agent"    = "PowerShell-Request"
}

$repoExists = $false
try {
    $checkUrl = "https://api.github.com/repos/$GitHubUser/$RepoName"
    $response = Invoke-RestMethod -Uri $checkUrl -Headers $headers -Method Get
    $repoExists = $true
    Write-Host "[*] Repository already exists on GitHub." -ForegroundColor Green
} catch {
    Write-Host "[*] Repository does not exist. Creating repository..." -ForegroundColor Yellow
    $body = @{
        name        = $RepoName
        description = "A premium Markdown Note-Taking application built with Flutter using MVVM architecture. Deployed on GitHub Pages."
        private     = $false
        has_issues  = $true
        has_projects= $true
        has_wiki    = $true
    } | ConvertTo-Json

    $createUrl = "https://api.github.com/user/repos"
    $response = Invoke-RestMethod -Uri $createUrl -Headers $headers -Body $body -Method Post -ContentType "application/json"
    Write-Host "[*] Successfully created repository on GitHub." -ForegroundColor Green
}

# 4. Set Remote Origin URL with PAT credential embeds
$RemoteUrl = "https://$GitHubUser`:$PAT@github.com/$GitHubUser/$RepoName.git"
try {
    $existingRemotes = git remote
    if ($existingRemotes -contains "origin") {
        git remote remove origin
    }
} catch {}
git remote add origin $RemoteUrl

Write-Host "[*] Pushing code to main branch..." -ForegroundColor Yellow
git branch -M main
git push -u origin main -f
Write-Host "[*] Pushed to remote main branch." -ForegroundColor Green

# 5. Build Flutter Web App
Write-Host "[*] Building Flutter Web project..." -ForegroundColor Yellow
Set-Location "$ProjectDir\frontend"
flutter build web --base-href="/$RepoName/"
Write-Host "[*] Flutter Web build completed." -ForegroundColor Green

# 6. Deploy build to gh-pages branch
Write-Host "[*] Deploying Flutter Web to gh-pages branch..." -ForegroundColor Yellow
$BuildDir = "$ProjectDir\frontend\build\web"
Set-Location $BuildDir

# Initialize separate temporary git in build output
if (Test-Path ".git") {
    Remove-Item -Recurse -Force ".git"
}
git init -b gh-pages
git config user.name "JAIN2309"
git config user.email "jain.git@example.com"
git add .
git commit -m "Deploy production build to GitHub Pages"
git remote add origin $RemoteUrl
git push -f origin gh-pages

Write-Host "==============================================" -ForegroundColor Green
Write-Host "SUCCESS!" -ForegroundColor Green
Write-Host "GitHub Code Repository: https://github.com/$GitHubUser/$RepoName" -ForegroundColor Green
Write-Host "Live App Demo (GitHub Pages): https://$GitHubUser.github.io/$RepoName/" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Green

# Return to root directory
Set-Location $ProjectDir
