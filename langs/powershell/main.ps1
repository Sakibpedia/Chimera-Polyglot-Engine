$line = [Console]::ReadLine()
if ($null -eq $line) { exit 0 }
$i = $line.IndexOf(' ')
if ($i -lt 0) { $op = $line; $arg = '' } else { $op = $line.Substring(0, $i); $arg = $line.Substring($i + 1) }
function Get-Rot13([string]$s) {
  -join ($s.ToCharArray() | ForEach-Object {
    $c = [int]$_
    if ($c -ge 65 -and $c -le 90) { [char](65 + (($c - 65 + 13) % 26)) }
    elseif ($c -ge 97 -and $c -le 122) { [char](97 + (($c - 97 + 13) % 26)) }
    else { $_ }
  })
}
function Test-Prime([long]$n) {
  if ($n -lt 2) { return $false }
  if ($n -lt 4) { return $true }
  if ($n % 2 -eq 0) { return $false }
  for ($i = 3; $i * $i -le $n; $i += 2) { if ($n % $i -eq 0) { return $false } }
  return $true
}
switch ($op) {
  'echo' { $r = $arg }
  'upper' { $r = $arg.ToUpperInvariant() }
  'lower' { $r = $arg.ToLowerInvariant() }
  'reverse' { $r = -join ($arg.ToCharArray() | ForEach-Object { $_ }) ; $r = -join ($arg.ToCharArray()[($arg.Length-1)..0]) }
  'palindrome' { $rev = -join ($arg.ToCharArray()[($arg.Length-1)..0]); $r = if ($arg -ceq $rev) { 'true' } else { 'false' } }
  'rot13' { $r = Get-Rot13 $arg }
  'words' { $r = [string]($arg -split '\s+' | Where-Object { $_ -ne '' }).Count }
  'fib' { $n = [int]$arg; $a = [bigint]0; $b = [bigint]1; for ($k=0; $k -lt $n; $k++) { $t=$a; $a=$b; $b=$t+$b }; $r = [string]$a }
  'prime' { $r = if (Test-Prime ([long]$arg)) { 'true' } else { 'false' } }
  'fact' { $n = [int]$arg; $x = [bigint]1; if ($n -ge 2) { for ($k=2; $k -le $n; $k++) { $x *= $k } }; $r = [string]$x }
  'sum' { $t = 0; foreach ($p in ($arg -split ',')) { $t += [long]$p.Trim() }; $r = [string]$t }
  'sort' { $v = @($arg -split ',' | ForEach-Object { [int]$_.Trim() } | Sort-Object); $r = $v -join ',' }
  'b64' { $r = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($arg)) }
  'sha256' { $sha = [Security.Cryptography.SHA256]::Create(); $r = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($arg))).Replace('-','').ToLowerInvariant() }
  default { $r = 'ERROR: unknown op' }
}
[Console]::WriteLine($r)
