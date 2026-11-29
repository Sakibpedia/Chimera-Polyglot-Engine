require 'digest'
require 'base64'
line = STDIN.gets
exit(0) if line.nil?
line = line.chomp
i = line.index(' ')
op, arg = i ? [line[0...i], line[(i+1)..]] : [line, '']
def rot13(s)
  s.tr('A-Za-z', 'N-ZA-Mn-za-m')
end
def prime(n)
  return false if n < 2
  return true if n < 4
  return false if n % 2 == 0
  i = 3
  while i * i <= n
    return false if n % i == 0
    i += 2
  end
  true
end
r = case op
    when 'echo' then arg
    when 'upper' then arg.upcase
    when 'lower' then arg.downcase
    when 'reverse' then arg.reverse
    when 'palindrome' then arg == arg.reverse ? 'true' : 'false'
    when 'rot13' then rot13(arg)
    when 'words' then arg.split.size.to_s
    when 'fib'
      a, b = 0, 1
      arg.to_i.times { a, b = b, a + b }
      a.to_s
    when 'prime' then prime(arg.to_i) ? 'true' : 'false'
    when 'fact'
      (2..arg.to_i).reduce(1) { |x, k| x * k }.to_s
    when 'sum' then arg.split(',').map { |x| x.to_i }.reduce(0, :+).to_s
    when 'sort' then arg.split(',').map { |x| x.to_i }.sort.join(',')
    when 'b64' then Base64.strict_encode64(arg)
    when 'sha256' then Digest::SHA256.hexdigest(arg)
    else 'ERROR: unknown op'
    end
puts r
