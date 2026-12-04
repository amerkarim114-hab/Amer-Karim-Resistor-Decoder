use strict; use warnings; use Test::More;
require "./rcode.pl";
is_deeply([decode(qw(brown black red gold))], [1000, 5]);
is_deeply([decode(qw(yellow violet orange silver))], [47000, 10]);
is_deeply([decode(qw(red red black brown brown))], [2200, 1]);
is(fmt(4700), "4.7 kΩ"); is(fmt(2200000), "2.2 MΩ"); is(fmt(330), "330 Ω");
for my $bad ([qw(pink black red gold)], [qw(brown black)], [qw(brown black red purple)]) { ok(!eval { decode(@$bad); 1 }, "rejects bad input"); }
for my $d1 (0 .. 9) { for my $d2 (0 .. 9) { my @n = sort keys %main::D; my %rev = reverse %main::D;
  my ($v) = decode($rev{$d1}, $rev{$d2}, "brown", "gold"); is($v, ($d1*10+$d2)*10, "digits $d1$d2"); } }
done_testing;
