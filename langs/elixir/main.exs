line = IO.gets(:stdio, :line) |> String.trim_trailing()
{i, op, arg} =
  case :binary.match(line, " ") do
    {n, _} -> {n, String.slice(line, 0, n), String.slice(line, n + 1, String.length(line))}
    :nomatch -> {0, line, ""}
  end
_ = i

rot13 = fn s ->
  s
  |> String.to_charlist()
  |> Enum.map(fn c ->
    cond do
      c >= 65 and c <= 90 -> rem(c - 65 + 13, 26) + 65
      c >= 97 and c <= 122 -> rem(c - 97 + 13, 26) + 97
      true -> c
    end
  end)
  |> List.to_string()
end

prime = fn n ->
  cond do
    n < 2 -> false
    n < 4 -> true
    rem(n, 2) == 0 -> false
    true ->
      limit = :math.sqrt(n) |> Float.ceil() |> trunc()
      Enum.all?(3..limit, fn i -> rem(n, i) != 0 end)
  end
end

fib = fn n ->
  {a, _b} = Enum.reduce(1..max(n, 1), {0, 1}, fn _, {x, y} -> {y, x + y} end)
  if n == 0, do: 0, else: a
end

r = cond do
  op == "echo" -> arg
  op == "upper" -> String.upcase(arg)
  op == "lower" -> String.downcase(arg)
  op == "reverse" -> String.reverse(arg)
  op == "palindrome" -> if arg == String.reverse(arg), do: "true", else: "false"
  op == "rot13" -> rot13.(arg)
  op == "words" -> arg |> String.split(~r/\s+/, trim: true) |> length() |> Integer.to_string()
  op == "fib" -> fib.(String.to_integer(arg)) |> Integer.to_string()
  op == "prime" -> if prime.(String.to_integer(arg)), do: "true", else: "false"
  op == "fact" -> Enum.reduce(2..max(String.to_integer(arg), 2), 1, fn x, acc -> x * acc end) |> Integer.to_string()
  op == "sum" -> arg |> String.split(",") |> Enum.map(&String.to_integer/1) |> Enum.sum() |> Integer.to_string()
  op == "sort" -> arg |> String.split(",") |> Enum.map(&String.to_integer/1) |> Enum.sort() |> Enum.join(",")
  op == "b64" -> Base.encode64(arg)
  op == "sha256" -> :crypto.hash(:sha256, arg) |> Base.encode16(case: :lower)
  true -> "ERROR: unknown op"
end
IO.puts(r)
