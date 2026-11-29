<?php
$line = fgets(STDIN);
if ($line === false) exit(0);
$line = rtrim($line, "\r\n");
$i = strpos($line, ' ');
$op = $i === false ? $line : substr($line, 0, $i);
$arg = $i === false ? '' : substr($line, $i + 1);
function rot13($s) { return strtr($s, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz', 'NOPQRSTUVWXYZABCDEFGHIJKLMnopqrstuvwxyzabcdefghijklm'); }
function prime($n) {
    if ($n < 2) return false;
    if ($n < 4) return true;
    if ($n % 2 == 0) return false;
    for ($i = 3; $i * $i <= $n; $i += 2) if ($n % $i == 0) return false;
    return true;
}
switch ($op) {
    case 'echo': $r = $arg; break;
    case 'upper': $r = strtoupper($arg); break;
    case 'lower': $r = strtolower($arg); break;
    case 'reverse': $r = strrev($arg); break;
    case 'palindrome': $r = $arg === strrev($arg) ? 'true' : 'false'; break;
    case 'rot13': $r = rot13($arg); break;
    case 'words': $r = (string)str_word_count($arg); break;
    case 'fib': $a = 0; $b = 1; $n = (int)$arg; for ($k = 0; $k < $n; $k++) { $t = $a; $a = $b; $b = $t + $b; } $r = (string)$a; break;
    case 'prime': $r = prime((int)$arg) ? 'true' : 'false'; break;
    case 'fact': $x = 1; $n = (int)$arg; for ($k = 2; $k <= $n; $k++) $x *= $k; $r = (string)$x; break;
    case 'sum': $t = 0; foreach (explode(',', $arg) as $p) $t += (int)trim($p); $r = (string)$t; break;
    case 'sort': $v = array_map('intval', explode(',', $arg)); sort($v, SORT_NUMERIC); $r = implode(',', $v); break;
    case 'b64': $r = base64_encode($arg); break;
    case 'sha256': $r = hash('sha256', $arg); break;
    default: $r = 'ERROR: unknown op';
}
echo $r, "\n";
