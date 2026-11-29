program Chimera;
{$mode objfpc}{$H+}
uses SysUtils, Classes, Math;

var
  line, argbuf, res, tmp, num: string;
  i, p, n, k, cnt: integer;
  a, b, t, x: QWord;
  vals: array of Int64;

procedure ReverseStr(var s: string);
var j, m: integer; t2: string;
begin
  m := Length(s); SetLength(t2, m);
  for j := 1 to m do t2[j] := s[m - j + 1];
  s := t2;
end;

procedure ParseInts(const s: string);
var pos, start: integer; parts: TStringList;
begin
  parts := TStringList.Create;
  parts.Delimiter := ','; parts.StrictDelimiter := True; parts.DelimitedText := s;
  SetLength(vals, parts.Count); cnt := parts.Count;
  for pos := 0 to parts.Count - 1 do vals[pos] := StrToInt64Def(Trim(parts[pos]), 0);
  parts.Free;
end;

procedure SortInts;
var i2, j2: integer; key: Int64;
begin
  for i2 := 1 to cnt - 1 do
  begin
    key := vals[i2]; j2 := i2 - 1;
    while (j2 >= 0) and (vals[j2] > key) do begin vals[j2+1] := vals[j2]; Dec(j2); end;
    vals[j2+1] := key;
  end;
end;

function IsPrime(n: Int64): boolean;
var i2: Int64;
begin
  Result := False;
  if n < 2 then Exit;
  if n < 4 then begin Result := True; Exit; end;
  if n mod 2 = 0 then Exit;
  i2 := 3;
  while i2 * i2 <= n do begin if n mod i2 = 0 then Exit; Inc(i2, 2); end;
  Result := True;
end;

begin
  ReadLn(line);
  p := Pos(' ', line);
  if p = 0 then begin res := line; argbuf := ''; end
  else begin res := Copy(line, 1, p - 1); argbuf := Copy(line, p + 1, MaxInt); end;
  if res = 'echo' then res := argbuf
  else if res = 'upper' then res := UpperCase(argbuf)
  else if res = 'lower' then res := LowerCase(argbuf)
  else if res = 'reverse' then begin res := argbuf; ReverseStr(res); end
  else if res = 'palindrome' then begin tmp := argbuf; ReverseStr(tmp); if tmp = argbuf then res := 'true' else res := 'false'; end
  else if res = 'rot13' then
  begin
    res := argbuf;
    for i := 1 to Length(res) do
    begin
      k := Ord(res[i]);
      if (k >= 65) and (k <= 90) then res[i] := Chr(65 + ((k - 65 + 13) mod 26))
      else if (k >= 97) and (k <= 122) then res[i] := Chr(97 + ((k - 97 + 13) mod 26));
    end;
  end
  else if res = 'words' then
  begin
    cnt := 0; i := 1;
    while i <= Length(argbuf) do
    begin
      while (i <= Length(argbuf)) and (argbuf[i] in [' ', #9]) do Inc(i);
      if i <= Length(argbuf) then Inc(cnt);
      while (i <= Length(argbuf)) and not (argbuf[i] in [' ', #9]) do Inc(i);
    end;
    res := IntToStr(cnt);
  end
  else if res = 'fib' then
  begin
    n := StrToIntDef(argbuf, 0); a := 0; b := 1;
    for i := 1 to n do begin t := a; a := b; b := t + b; end;
    res := UIntToStr(a);
  end
  else if res = 'prime' then
  begin
    if IsPrime(StrToInt64Def(argbuf, 0)) then res := 'true' else res := 'false';
  end
  else if res = 'fact' then
  begin
    n := StrToIntDef(argbuf, 0); x := 1;
    if n >= 2 then for i := 2 to n do x := x * QWord(i);
    res := UIntToStr(x);
  end
  else if res = 'sum' then
  begin
    ParseInts(argbuf); x := 0;
    for i := 0 to cnt - 1 do x := x + QWord(vals[i]);
    res := UIntToStr(x);
  end
  else if res = 'sort' then
  begin
    ParseInts(argbuf); SortInts; res := '';
    for i := 0 to cnt - 1 do
    begin
      if i > 0 then res := res + ',';
      res := res + IntToStr(vals[i]);
    end;
  end
  else res := 'ERROR: unknown op';
  WriteLn(res);
end.
