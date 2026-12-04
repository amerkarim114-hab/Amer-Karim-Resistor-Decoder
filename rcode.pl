#!/usr/bin/perl
# Amer Karim Resistor Color Code Decoder (Perl): 4 and 5 band resistors.
use strict; use warnings;
our %D = (black=>0,brown=>1,red=>2,orange=>3,yellow=>4,green=>5,blue=>6,violet=>7,grey=>8,white=>9);
my %M = (%D, gold=>-1, silver=>-2);
my %T = (brown=>1,red=>2,green=>0.5,blue=>0.25,violet=>0.1,grey=>0.05,gold=>5,silver=>10);
sub decode {
  my @b = map { lc } @_;
  die "need 4 or 5 bands\n" unless @b == 4 || @b == 5;
  my $n = @b == 4 ? 2 : 3; my $v = 0;
  for my $i (0 .. $n - 1) { die "bad digit band $b[$i]\n" unless exists $D{$b[$i]}; $v = $v * 10 + $D{$b[$i]}; }
  die "bad multiplier $b[$n]\n" unless exists $M{$b[$n]};
  die "bad tolerance $b[$n+1]\n" unless exists $T{$b[$n+1]};
  return ($v * 10 ** $M{$b[$n]}, $T{$b[$n+1]});
}
sub fmt { my $r = shift; return $r >= 1e6 ? sprintf("%.4g MΩ", $r/1e6) : $r >= 1e3 ? sprintf("%.4g kΩ", $r/1e3) : sprintf("%.4g Ω", $r); }
unless (caller) { my ($r, $t) = decode(@ARGV); print fmt($r), " +-$t%\n"; }
1;
