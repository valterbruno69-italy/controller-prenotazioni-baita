@echo off
title Baita Manager - Server Web
color 0A
echo ========================================
echo   BAITA MANAGER - SERVER WEB LOCALE
echo ========================================
echo.

:: Cerca se Python è installato
python --version >nul 2>&1
if %errorlevel% == 0 (
    echo [OK] Python trovato!
    echo Avvio server su http://localhost:8080
    echo.
    start http://localhost:8080
    python -m http.server 8080
    goto :end
)

:: Cerca Node.js
node --version >nul 2>&1
if %errorlevel% == 0 (
    echo [OK] Node.js trovato!
    echo Avvio server su http://localhost:3000
    echo.
    start http://localhost:3000
    npx serve -l 3000
    goto :end
)

:: Nessun server trovato - usa PowerShell
echo [INFO] Uso il server integrato di Windows...
echo Avvio server su http://localhost:8080
echo.
start http://localhost:8080

powershell -Command "
Add-Type -AssemblyName System.Web;
$listener = New-Object System.Net.HttpListener;
$listener.Prefixes.Add('http://localhost:8080/');
try {
    $listener.Start();
    Write-Host 'Server avviato! Apri http://localhost:8080' -ForegroundColor Green;
    Write-Host 'Premi Ctrl+C per fermare il server' -ForegroundColor Yellow;
    
    while ($listener.IsListening) {
        $context = $listener.GetContext();
        $request = $context.Request;
        $response = $context.Response;
        
        $path = $request.Url.LocalPath;
        if ($path -eq '/') { $path = '/index.html' }
        
        $filePath = Join-Path (Get-Location) $path.TrimStart('/');
        
        if (Test-Path $filePath) {
            $content = Get-Content $filePath -Raw -Encoding UTF8;
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($content);
            
            switch ([System.IO.Path]::GetExtension($filePath).ToLower()) {
                '.html' { $response.ContentType = 'text/html; charset=utf-8' }
                '.js'   { $response.ContentType = 'application/javascript' }
                '.json' { $response.ContentType = 'application/json' }
                '.css'  { $response.ContentType = 'text/css' }
                '.ico'  { $response.ContentType = 'image/x-icon' }
                default { $response.ContentType = 'application/octet-stream' }
            }
            
            $response.ContentLength64 = $buffer.Length;
            $response.OutputStream.Write($buffer, 0, $buffer.Length);
        } else {
            $response.StatusCode = 404;
            $msg = 'File non trovato: ' + $path;
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($msg);
            $response.ContentLength64 = $buffer.Length;
            $response.OutputStream.Write($buffer, 0, $buffer.Length);
        }
        
        $response.Close();
    }
} catch {
    Write-Host 'Errore: Impossibile avviare il server' -ForegroundColor Red;
    Write-Host 'Assicurati che la porta 8080 non sia già in uso' -ForegroundColor Red;
} finally {
    $listener.Stop();
}
"

:end
pause