# HEX to RGB565 Converter for Nextion
# Usage: .\hex2rgb565.ps1 FFFFFF
#        .\hex2rgb565.ps1 #FF0000
#        .\hex2rgb565.ps1  (interactive mode)

param([string]$HexColor)

function Convert-HexToRGB565 {
    param([string]$Hex)
    
    $Hex = $Hex.TrimStart('#').Trim()
    
    if ($Hex -notmatch '^[0-9A-Fa-f]{6}$') {
        return $null
    }
    
    $color = [Convert]::ToUInt32($Hex, 16)
    return (($color -shr 8) -band 0xF800) -bor (($color -shr 5) -band 0x07E0) -bor (($color -shr 3) -band 0x001F)
}

# Interactive mode if no argument
if (-not $HexColor) {
    Clear-Host
    Write-Host "HEX to RGB565 Converter" -ForegroundColor Cyan
    Write-Host "[ENTER] Copy last  [ESC] Quit`n" -ForegroundColor DarkGray
    
    $lastResult = $null
    $buffer = ""
    
    # İlk prompt
    Write-Host "HEX: " -NoNewline -ForegroundColor Yellow
    
    while ($true) {
        $key = [Console]::ReadKey($true)
        
        switch ($key.Key) {
            'Escape' { 
                Write-Host "`n"
                exit 
            }
            'Enter' {
                # Boş satırda Enter = son sonucu kopyala
                if ($buffer.Length -eq 0 -and $null -ne $lastResult) {
                    Set-Clipboard $lastResult
                    Write-Host "-> Copied: $lastResult" -ForegroundColor Green
                    Write-Host "HEX: " -NoNewline -ForegroundColor Yellow
                }
                elseif ($buffer.Length -gt 0) {
                    # Yarım kalmış giriş varsa sil ve yeni satır
                    Write-Host ""
                    $buffer = ""
                    Write-Host "HEX: " -NoNewline -ForegroundColor Yellow
                }
            }
            default {
                $char = $key.KeyChar
                if ($char -match '[0-9A-Fa-f]') {
                    # 6 karakter tamamsa yeni satıra geç ve sıfırla
                    if ($buffer.Length -ge 6) {
                        Write-Host ""
                        $buffer = ""
                        Write-Host "HEX: " -NoNewline -ForegroundColor Yellow
                    }
                    
                    $buffer += $char
                    Write-Host $char -NoNewline
                    
                    if ($buffer.Length -eq 6) {
                        $lastResult = Convert-HexToRGB565 $buffer
                        Write-Host " = $lastResult" -ForegroundColor Green -NoNewline
                    }
                }
            }
        }
    }
}
else {
    $result = Convert-HexToRGB565 $HexColor
    if ($null -ne $result) {
        Write-Host $result
    }
    else {
        Write-Host "Invalid HEX: $HexColor" -ForegroundColor Red
    }
}
