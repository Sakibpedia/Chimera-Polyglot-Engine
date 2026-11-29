let rot13 s =
  String.map (fun c ->
    let k = Char.code c in
    if k >= 65 && k <= 90 then Char.chr (65 + (k - 65 + 13) mod 26)
    else if k >= 97 && k <= 122 then Char.chr (97 + (k - 97 + 13) mod 26)
    else c) s

let rev s = String.make (String.length s) ' ' |> fun r ->
  for i = 0 to String.length s - 1 do r.[i] <- s.[String.length s - 1 - i] done; r

let rec prime_loop n i = if i * i > n then true else if n mod i = 0 then false else prime_loop n (i + 2)
let prime n = if n < 2 then false else if n < 4 then true else if n mod 2 = 0 then false else prime_loop n 3

let split_char d s =
  let rec go acc start =
    match String.index_from_opt s start d with
    | None -> List.rev (String.sub s start (String.length s - start) :: acc)
    | Some p -> go (String.sub s start (p - start) :: acc) (p + 1)
  in go [] 0

let () =
  let line = read_line () in
  let p = try String.index line ' ' with Not_found -> -1 in
  let op = if p < 0 then line else String.sub line 0 p in
  let arg = if p < 0 then "" else String.sub line (p + 1) (String.length line - p - 1) in
  let nums = List.map Int64.of_string (split_char ',' arg) in
  let r =
    match op with
    | "echo" -> arg
    | "upper" -> String.uppercase_ascii arg
    | "lower" -> String.lowercase_ascii arg
    | "reverse" -> rev arg
    | "palindrome" -> if arg = rev arg then "true" else "false"
    | "rot13" -> rot13 arg
    | "words" -> string_of_int (List.length (String.split_on_char ' ' (String.trim arg)))
    | "fib" -> let n = int_of_string arg in let rec loop k a b = if k = 0 then a else loop (k-1) b (Int64.add a b) in Int64.to_string (loop n 0L 1L)
    | "prime" -> if prime (int_of_string arg) then "true" else "false"
    | "fact" -> let n = int_of_string arg in let rec loop k acc = if k > n then acc else loop (k+1) (Int64.mul acc (Int64.of_int k)) in Int64.to_string (loop 2 1L)
    | "sum" -> Int64.to_string (List.fold_left Int64.add 0L nums)
    | "sort" -> String.concat "," (List.map Int64.to_string (List.sort compare nums))
    | _ -> "ERROR: unknown op"
  in print_endline r
