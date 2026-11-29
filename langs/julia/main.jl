import Base64
line = readline(stdin)
i = findfirst(isequal(' '), line)
op, arg = i === nothing ? (line, "") : (line[1:i-1], line[i+1:end])
rot13(s) = map(c -> if 'A' <= c <= 'Z' Char('A' + (c - 'A' + 13) % 26) elseif 'a' <= c <= 'z' Char('a' + (c - 'a' + 13) % 26) else c end, s)
function prime(n::Integer)
    n < 2 && return false
    n < 4 && return true
    n % 2 == 0 && return false
    i = 3
    while i * i <= n; n % i == 0 && return false; i += 2 end
    true
end
r = if op == "echo" arg
elseif op == "upper" uppercase(arg)
elseif op == "lower" lowercase(arg)
elseif op == "reverse" reverse(arg)
elseif op == "palindrome" arg == reverse(arg) ? "true" : "false"
elseif op == "rot13" rot13(arg)
elseif op == "words" string(length(split(arg)))
elseif op == "fib" begin n = parse(Int, arg); a, b = big(0), big(1); for _ in 1:n; a, b = b, a + b end; string(a) end
elseif op == "prime" prime(parse(Int, arg)) ? "true" : "false"
elseif op == "fact" string(factorial(big(parse(Int, arg))))
elseif op == "sum" string(sum(x -> parse(Int, strip(x)), split(arg, ",")))
elseif op == "sort" join(sort(map(x -> parse(Int, strip(x)), split(arg, ","))), ",")
elseif op == "b64" String(Base64.base64encode(arg))
else "ERROR: unknown op"
end
println(r)
