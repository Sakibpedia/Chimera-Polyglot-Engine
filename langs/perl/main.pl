use strict;
use warnings;
use Digest::SHA qw(sha256_hex);
use MIME::Base64 qw(encode_base64);

my $line = <STDIN>;
exit(0) unless defined $line;
$line =~ s/\r?\n$//;
my ($op, $arg) = $line =~ /^(\S*)(?: (.*))?$/s;
$arg = '' unless defined $arg;

sub rot13 { my $s = shift; $s =~ tr/A-Za-z/N-ZA-Mn-za-m/; return $s; }
sub prime {
    my $n = shift;
    return 0 if $n < 2;
    return 1 if $n < 4;
    return 0 if $n % 2 == 0;
    for (my $i = 3; $i * $i <= $n; $i += 2) { return 0 if $n % $i == 0; }
    return 1;
}
my $r;
if    ($op eq 'echo') { $r = $arg }
elsif ($op eq 'upper') { $r = uc $arg }
elsif ($op eq 'lower') { $r = lc $arg }
elsif ($op eq 'reverse') { $r = reverse $arg }
elsif ($op eq 'palindrome') { my $t = reverse $arg; $r = $arg eq $t ? 'true' : 'false' }
elsif ($op eq 'rot13') { $r = rot13($arg) }
elsif ($op eq 'words') { my @w = split ' ', $arg; $r = scalar @w }
elsif ($op eq 'fib') { my ($a, $b) = (0, 1); for (1 .. $arg) { my $t = $a; $a = $b; $b = $t + $b } $r = $a }
elsif ($op eq 'prime') { $r = prime($arg) ? 'true' : 'false' }
elsif ($op eq 'fact') { my $x = 1; for my $k (2 .. $arg) { $x *= $k } $r = $x }
elsif ($op eq 'sum') { my $t = 0; $t += $_ for split ',', $arg; $r = $t }
elsif ($op eq 'sort') { $r = join ',', sort { $a <=> $b } split ',', $arg }
elsif ($op eq 'b64') { $r = encode_base64($arg, '') }
elsif ($op eq 'sha256') { $r = sha256_hex($arg) }
else { $r = 'ERROR: unknown op' }
print "$r\n";
