# Test Login Script

$loginData = @{
  email = "test.patient@mediconnect.com"
  password = "Test123!"
} | ConvertTo-Json

Write-Host "`n🔐 Testing login..." -ForegroundColor Cyan

try {
  $response = Invoke-WebRequest -Uri "http://localhost:5000/api/auth/login" -Method POST -Body $loginData -ContentType "application/json"
  $result = $response.Content | ConvertFrom-Json
  
  Write-Host "`n✅ Login Successful!" -ForegroundColor Green
  Write-Host "User: $($result.data.user.firstName) $($result.data.user.lastName)" -ForegroundColor Yellow
  Write-Host "Role: $($result.data.user.role)" -ForegroundColor Yellow
  
} catch {
  Write-Host "`n❌ Login Failed!" -ForegroundColor Red
  
  if ($_.ErrorDetails.Message) {
    $error = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host "Error: $($error.message)" -ForegroundColor Yellow
    
    Write-Host "`n💡 TIP: User does not exist. Register first at:" -ForegroundColor Cyan
    Write-Host "   http://localhost:3000" -ForegroundColor White
  } else {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Yellow
  }
}
