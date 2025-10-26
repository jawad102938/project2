# PowerShell script to create .env file for Mediconnect backend

$envContent = @"
# Server Configuration
PORT=5000
NODE_ENV=development

# MongoDB Atlas Connection
MONGODB_URI=mongodb+srv://22sp014se_db_user:faz5r1zKOvINIzXI@cluster0.lvwqyhq.mongodb.net/mediconnect?retryWrites=true&w=majority

# JWT Configuration
JWT_SECRET=mediconnect-super-secret-jwt-key-2024-change-this-in-production-faz5r1zKOvINIzXI
JWT_EXPIRE=7d

# Frontend URL
FRONTEND_URL=http://localhost:3000
"@

# Save to backend/.env
$envPath = Join-Path $PSScriptRoot "backend\.env"
$envContent | Out-File -FilePath $envPath -Encoding UTF8 -NoNewline

Write-Host "✅ .env file created successfully at: $envPath" -ForegroundColor Green
Write-Host ""
Write-Host "Now restart your backend server:" -ForegroundColor Yellow
Write-Host "  cd backend" -ForegroundColor Cyan
Write-Host "  npm start" -ForegroundColor Cyan
Write-Host ""
Write-Host "You should see: ✅ MongoDB Connected" -ForegroundColor Green

