<#  Mağaza metinlerini ve görsellerini Play'e girer; İNCELEMEYE GÖNDERMEZ.
    Parametresiz: yalnızca doğrular (düzenleme silinir). -Kaydet: Play Console'a kaydeder,
    kullanıcı "Yayınlamaya genel bakış" sayfasından kendisi gönderir.
    Play kaydı incelemeye göndermeden kabul etmezse hiçbir şey kaydedilmez (22 Aralık 2026'da etmedi).
    -Kaydet -IncelemeyeGider: kayıt kendiliğinden incelemeye gider. Yalnızca kullanıcı onaylayınca;
    "Yönetilen yayınlama" açık değilse inceleme bitince kendiliğinden YAYINLANIR.
    -SadeceMetin: görsellere dokunmaz. #>
param([switch]$Kaydet, [switch]$IncelemeyeGider, [switch]$SadeceMetin)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Net.Http
$store = Split-Path $PSScriptRoot; $app = 'applications/com.akidesoft.calc'
$root = 'https://androidpublisher.googleapis.com/androidpublisher/v3'
$user = & gcloud auth print-access-token
$sa = 'play-publisher@play-publisher-514709.iam.gserviceaccount.com'
$tok = (Invoke-RestMethod -Method Post -Uri "https://iamcredentials.googleapis.com/v1/projects/-/serviceAccounts/${sa}:generateAccessToken" -Headers @{Authorization = "Bearer $user" } -ContentType 'application/json' -Body '{"scope":["https://www.googleapis.com/auth/androidpublisher"],"lifetime":"3600s"}').accessToken
$http = New-Object Net.Http.HttpClient; $http.Timeout = [TimeSpan]::FromMinutes(3)
$http.DefaultRequestHeaders.Authorization = New-Object Net.Http.Headers.AuthenticationHeaderValue 'Bearer', $tok
[Net.ServicePointManager]::DefaultConnectionLimit = 8
function New-Task($method, $url, $content) {
  $r = New-Object Net.Http.HttpRequestMessage (New-Object Net.Http.HttpMethod $method), $url
  if ($content) { $r.Content = $content }
  $http.SendAsync($r)
}
function Read-Result($task, $what) {
  $r = $task.GetAwaiter().GetResult(); $b = $r.Content.ReadAsStringAsync().GetAwaiter().GetResult()
  if (-not $r.IsSuccessStatusCode) { throw "$what -> $([int]$r.StatusCode) $b" }
  if ($b) { $b | ConvertFrom-Json }
}
function New-Json($o) { New-Object Net.Http.StringContent ($o | ConvertTo-Json -Compress), ([Text.Encoding]::UTF8), 'application/json' }
$id = (Read-Result (New-Task POST "$root/$app/edits" (New-Json @{})) 'edit').id; $done = $false
try {
  $dirs = Get-ChildItem $store -Directory | Where-Object { Test-Path "$($_.FullName)\title.txt" }
  foreach ($d in $dirs) {
    $l = $d.Name; $t = @{}
    foreach ($f in 'title', 'short_description', 'full_description') { $t[$f] = [IO.File]::ReadAllText("$($d.FullName)\$f.txt", [Text.Encoding]::UTF8) }
    $null = Read-Result (New-Task PUT "$root/$app/edits/$id/listings/$l" (New-Json @{language = $l; title = $t.title; shortDescription = $t.short_description; fullDescription = $t.full_description })) "metin $l"
  }
  "Metinler: $($dirs.Count) dil"
  $map = [ordered]@{ phoneScreenshots = 'phone'; sevenInchScreenshots = 'tablet'; tenInchScreenshots = 'tablet'; featureGraphic = 'feature' }
  # Diller paralel; bir dilin aynı türdeki görselleri sırayla (sıra korunsun).
  $n = 0
  if (-not $SadeceMetin) { foreach ($type in $map.Keys) {
    foreach ($s in @(foreach ($d in $dirs) { @{ l = $d.Name; t = New-Task DELETE "$root/$app/edits/$id/listings/$($d.Name)/$type" } })) { $null = Read-Result $s.t "sil $($s.l) $type" }
    foreach ($i in 1..5) {
      $up = @(foreach ($d in $dirs) {
          $p = "$($d.FullName)\$($map[$type])\$i.png"
          if (Test-Path $p) {
            $c = New-Object Net.Http.ByteArrayContent (, [IO.File]::ReadAllBytes($p)); $c.Headers.ContentType = 'image/png'
            @{ l = $d.Name; t = New-Task POST "https://androidpublisher.googleapis.com/upload/androidpublisher/v3/$app/edits/$id/listings/$($d.Name)/${type}?uploadType=media" $c }
          } })
      foreach ($s in $up) { $null = Read-Result $s.t "gorsel $($s.l) $type $i"; $n++ }
    }
  } }
  "Gorseller: $n"
  $null = Read-Result (New-Task POST "$root/$app/edits/${id}:validate") 'dogrulama'; 'Dogrulama: tamam'
  if ($Kaydet) {
    $q = if ($IncelemeyeGider) { '' } else { 'changesNotSentForReview=true&' }
    $null = Read-Result (New-Task POST "$root/$app/edits/${id}:commit?${q}changesInReviewBehavior=ERROR_IF_IN_REVIEW") 'kayit'
    $done = $true; if ($IncelemeyeGider) { 'Kaydedildi; incelemeye gitti.' } else { 'Kaydedildi; incelemeye GONDERILMEDI.' }
  }
} finally { if (-not $done) { $null = New-Task DELETE "$root/$app/edits/$id"; Start-Sleep 2; 'Duzenleme silindi (Play degismedi).' } }
