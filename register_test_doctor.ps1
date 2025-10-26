# Register Test Doctor Script

$doctorData = @{
  email = "dr.john.smith@test.com"
  password = "Test123!"
  firstName = "John"
  lastName = "Smith"
  phone = "+1234567890"
  specialization = "Cardiology"
  qualifications = @(@{
    degree = "MD"
    institution = "Harvard Medical School"
    year = 2015
  })
  licenseNumber = "MD123456"
  experience = 8
  onlineConsultationFee = 100
  homeVisitFee = 200
  bio = "Experienced cardiologist specializing in heart diseases and preventive care"
} | ConvertTo-Json -Depth 10

Write-Host "`n🏥 Registering Dr. John Smith..." -ForegroundColor Cyan
Write-Host "📧 Email: dr.john.smith@test.com" -ForegroundColor Yellow
Write-Host "🔑 Password: Test123!" -ForegroundColor Yellow

try {
  $response = Invoke-WebRequest -Uri "http://localhost:5000/api/auth/register/doctor" -Method POST -Body $doctorData -ContentType "application/json"
  $result = $response.Content | ConvertFrom-Json
  
  Write-Host "`n✅ Doctor Registered Successfully!" -ForegroundColor Green
  Write-Host "🆔 Doctor ID: $($result.data.user._id)" -ForegroundColor Yellow
  Write-Host "📋 Status: $($result.data.user.status)" -ForegroundColor Yellow
  
  Write-Host "`n⚠️  NEXT STEP: ACTIVATE DOCTOR IN MONGODB!" -ForegroundColor Red -BackgroundColor Yellow
  Write-Host "1. Go to: https://cloud.mongodb.com" -ForegroundColor White
  Write-Host "2. Browse Collections -> mediconnect -> users" -ForegroundColor White
  Write-Host "3. Find doctor with ID: $($result.data.user._id)" -ForegroundColor White
  Write-Host "4. Edit Document:" -ForegroundColor White
  Write-Host "   - Change 'status' from 'pending' to 'active'" -ForegroundColor White
  Write-Host "   - Change 'isVerified' from false to true" -ForegroundColor White
  Write-Host "5. Click Update" -ForegroundColor White
  
  Write-Host "`nDoctor Data:" -ForegroundColor Cyan
  $result.data.user | Select-Object _id, firstName, lastName, email, specialization, status, isVerified | Format-List
  
} catch {
  Write-Host "`n❌ Error: $($_.Exception.Message)" -ForegroundColor Red
  if ($_.ErrorDetails.Message) {
    $errorData = $_.ErrorDetails.Message | ConvertFrom-Json
    Write-Host "Details: $($errorData.message)" -ForegroundColor Red
  }
}

