#!/usr/bin/env bash
IFS= read -r line || exit 0
if [[ "$line" == *" "* ]]; then
  op="${line%% *}"
  arg="${line#* }"
else
  op="$line"
  arg=""
fi
case "$op" in
  echo) printf '%s\n' "$arg" ;;
  upper) printf '%s\n' "$arg" | tr '[:lower:]' '[:upper:]' ;;
  lower) printf '%s\n' "$arg" | tr '[:upper:]' '[:lower:]' ;;
  reverse)
    out=""
    for (( i=${#arg}-1; i>=0; i-- )); do out+="${arg:i:1}"; done
    printf '%s\n' "$out" ;;
  palindrome)
    out=""
    for (( i=${#arg}-1; i>=0; i-- )); do out+="${arg:i:1}"; done
    [[ "$arg" == "$out" ]] && printf 'true\n' || printf 'false\n' ;;
  rot13) printf '%s\n' "$arg" | tr 'A-Za-z' 'N-ZA-Mn-za-m' ;;
  words) printf '%s\n' "$arg" | wc -w | tr -d ' ' ;;
  fib)
    a=0; b=1
    for (( i=0; i<arg; i++ )); do t=$a; a=$b; b=$((t+b)); done
    printf '%s\n' "$a" ;;
  prime)
    n=$arg
    if (( n < 2 )); then printf 'false\n'
    elif (( n < 4 )); then printf 'true\n'
    elif (( n % 2 == 0 )); then printf 'false\n'
    else
      ok=1
      for (( i=3; i*i<=n; i+=2 )); do if (( n % i == 0 )); then ok=0; break; fi; done
      (( ok )) && printf 'true\n' || printf 'false\n'
    fi ;;
  fact)
    x=1
    for (( i=2; i<=arg; i++ )); do x=$((x*i)); done
    printf '%s\n' "$x" ;;
  sum)
    t=0
    IFS=',' read -ra parts <<< "$arg"
    for p in "${parts[@]}"; do t=$((t + p)); done
    printf '%s\n' "$t" ;;
  sort)
    IFS=',' read -ra parts <<< "$arg"
    printf '%s\n' "${parts[@]}" | sort -n | paste -sd, - ;;
  b64) printf '%s' "$arg" | base64 ;;
  sha256) printf '%s' "$arg" | sha256sum | cut -d' ' -f1 ;;
  *) printf '%s\n' 'ERROR: unknown op' ;;
esac
