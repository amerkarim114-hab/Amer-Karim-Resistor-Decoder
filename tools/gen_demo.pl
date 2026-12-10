#!/usr/bin/perl
# Regenerate demo_data.json and the data block of index.html.
#
# Every row on the live page comes from the module itself: this script decodes a
# list of real resistors and encodes the E12 series, then writes the results into
# the page. Run from the repository root:
#
#   perl tools/gen_demo.pl --index index.html
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../lib";
use Resistor::Decoder qw(decode encode format_value nearest e_series %TOLERANCE);
use JSON::PP ();
use Getopt::Long qw(GetOptions);

my ($out, $index) = ('demo_data.json', undef);
GetOptions('out=s' => \$out, 'index=s' => \$index) or die "bad options\n";

my @examples = (
    [qw(brown black red gold)],
    [qw(yellow violet orange silver)],
    [qw(red red black brown brown)],
    [qw(green blue black gold)],
    [qw(orange orange orange gold)],
    [qw(brown black black brown brown brown)],
    [qw(violet green black gold)],
    [qw(white white white gold)],
);

my @resistors;
for my $bands (@examples) {
    my $r = decode(@$bands);
    push @resistors, {
        bands     => join(' ', @$bands),
        value     => $r->{value},
        text      => format_value($r->{value}),
        tolerance => $r->{tolerance},
        digits    => $r->{digits},
        tempco    => $r->{tempco},
    };
}

my @series;
for my $mantissa (e_series('E12')) {
    my $value = $mantissa * 10;   # one decade up: 100, 120, ... 820
    my @bands = encode($value);
    my ($back) = decode(@bands);
    die "round trip failed for $value\n" unless $back == $value;
    push @series, {
        value => $value,
        text  => format_value($value),
        bands => join(' ', @bands),
    };
}

my $data = {
    resistors => \@resistors,
    series    => \@series,
    series_name => 'E12',
};

my $json = JSON::PP->new->canonical->encode($data);
open my $fh, '>', $out or die "cannot write $out: $!\n";
print {$fh} "$json\n";
close $fh;
print "wrote $out: " . scalar(@resistors) . " resistors, " . scalar(@series) . " series values\n";

if (defined $index) {
    open my $in, '<', $index or die "cannot read $index: $!\n";
    local $/;
    my $html = <$in>;
    close $in;
    my $start = index($html, '<script id="data" type="application/json">');
    die "no data block in $index\n" if $start < 0;
    $start = index($html, '>', $start) + 1;
    my $end = index($html, '</script>', $start);
    substr($html, $start, $end - $start) = $json;
    open my $out_fh, '>', $index or die "cannot write $index: $!\n";
    print {$out_fh} $html;
    close $out_fh;
    print "rewrote the data block in $index\n";
}
