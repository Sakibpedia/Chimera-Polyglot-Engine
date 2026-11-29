#!/usr/bin/env escript
%%! -noshell
main(_) ->
    Raw = io:get_line(""),
    Line = string:trim(Raw, both),
    Pos = string:str(Line, " "),
    {Op, Arg} = case Pos of
        0 -> {Line, ""};
        N -> {string:sub_string(Line, 1, N - 1), string:sub_string(Line, N + 1)}
    end,
    R = run(Op, Arg),
    io:format("~s~n", [R]).

run("echo", A) -> A;
run("upper", A) -> string:to_upper(A);
run("lower", A) -> string:to_lower(A);
run("reverse", A) -> lists:reverse(A);
run("palindrome", A) -> case A == lists:reverse(A) of true -> "true"; false -> "false" end;
run("rot13", A) -> rot13(A);
run("words", A) -> integer_to_list(length(string:tokens(A, " \t\r\n")));
run("fib", A) ->
    N = list_to_integer(A),
    {R, _} = fib(N, 0, 1),
    integer_to_list(R);
run("prime", A) -> case prime(list_to_integer(A)) of true -> "true"; false -> "false" end;
run("fact", A) -> integer_to_list(lists:foldl(fun(X, Acc) -> X * Acc end, 1, lists:seq(2, list_to_integer(A))));
run("sum", A) -> integer_to_list(lists:sum([list_to_integer(X) || X <- string:tokens(A, ",")]));
run("sort", A) -> string:join([integer_to_list(X) || X <- lists:sort([list_to_integer(V) || V <- string:tokens(A, ",")])], ",");
run("b64", A) -> binary_to_list(base64:encode(A));
run(_, _) -> "ERROR: unknown op".

rot13(S) -> [rot13c(C) || C <- S].
rot13c(C) when C >= $A, C =< $Z -> $A + (C - $A + 13) rem 26;
rot13c(C) when C >= $a, C =< $z -> $a + (C - $a + 13) rem 26;
rot13c(C) -> C.

fib(0, A, _) -> {A, 0};
fib(N, A, B) -> fib(N - 1, B, A + B).

prime(N) when N < 2 -> false;
prime(N) when N < 4 -> true;
prime(N) when N rem 2 == 0 -> false;
prime(N) -> prime_loop(N, 3).
prime_loop(N, I) when I * I > N -> true;
prime_loop(N, I) -> case N rem I of 0 -> false; _ -> prime_loop(N, I + 2) end.
