#!/usr/bin/perl
# Compatibility wrapper: the first version of this repository was a single
# rcode.pl that exported decode() and fmt(). Both still work here, and the CLI
# behaves as it did:
#
#   perl rcode.pl brown black red gold     ->  1 kΩ +-5%
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/lib";
use Resistor::Decoder qw(decode format_value);

our %D = %Resistor::Decoder::DIGIT;
our %M = %Resistor::Decoder::MULTIPLIER;
our %T = %Resistor::Decoder::TOLERANCE;

sub fmt { return format_value(@_) }

unless (caller) {
    my ($ohms, $tol) = eval { decode(@ARGV) };
    if ($@) {
        chomp(my $message = $@);
        print STDERR "error: $message\n";
        exit 1;
    }
    printf "%s +-%g%%\n", format_value($ohms), $tol;
}
1;
