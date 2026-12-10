package Resistor::Decoder;

# Amer Karim Resistor Decoder - read resistor colour bands, and go the other way.
#
#   decode(qw(brown black red gold))     -> value 1000, tolerance 5
#   encode(4700)                          -> (yellow, violet, red, gold)
#   nearest(4700, 'E12')                  -> 4700
#
# The band tables are the IEC 60062 ones: four bands carry two significant
# digits, five bands carry three, six bands add a temperature coefficient.

use strict;
use warnings;
use Exporter 'import';

our $VERSION = '1.00';

our @EXPORT_OK = qw(
    decode encode nearest parse_value format_value e_series
    %DIGIT %MULTIPLIER %TOLERANCE %TEMPCO
);

our %EXPORT_TAGS = ( all => \@EXPORT_OK );

# Significant digits.
our %DIGIT = (
    black  => 0, brown => 1, red   => 2, orange => 3, yellow => 4,
    green  => 5, blue  => 6, violet => 7, grey  => 8, white  => 9,
);

# Multiplier bands: gold and silver are the two negative decades.
our %MULTIPLIER = (
    %DIGIT,
    gold   => -1,
    silver => -2,
);

# Tolerance bands, in percent.
our %TOLERANCE = (
    brown  => 1,
    red    => 2,
    green  => 0.5,
    blue   => 0.25,
    violet => 0.1,
    grey   => 0.05,
    gold   => 5,
    silver => 10,
    none   => 20,
);

# Temperature coefficient bands, in ppm per kelvin (six-band resistors only).
our %TEMPCO = (
    brown  => 100,
    red    => 200,
    orange => 15,
    yellow => 25,
    green  => 20,
    blue   => 10,
    violet => 5,
    grey   => 1,
);

# The E-series of preferred values, as the two-digit mantissas of each decade.
my %E_SERIES = (
    E6  => [10, 15, 22, 33, 47, 68],
    E12 => [10, 12, 15, 18, 22, 27, 33, 39, 47, 56, 68, 82],
    E24 => [10, 11, 12, 13, 15, 16, 18, 20, 22, 24, 27, 30, 33, 36, 39, 43,
            47, 51, 56, 62, 68, 75, 82, 91],
);

sub _lower { my @in = @_; return map { defined $_ ? lc $_ : '' } @in }

sub decode {
    my @bands = _lower(@_);
    die "need 4, 5 or 6 bands, got " . scalar(@bands) . "\n"
        unless @bands == 4 || @bands == 5 || @bands == 6;

    my $digits = @bands == 4 ? 2 : 3;
    my $value = 0;
    for my $i (0 .. $digits - 1) {
        my $band = $bands[$i];
        die "band " . ($i + 1) . " ($band) is not a digit colour\n"
            unless exists $DIGIT{$band};
        $value = $value * 10 + $DIGIT{$band};
    }

    my $mult_band = $bands[$digits];
    die "band " . ($digits + 1) . " ($mult_band) is not a multiplier colour\n"
        unless exists $MULTIPLIER{$mult_band};

    my $tol_band = $bands[$digits + 1];
    die "band " . ($digits + 2) . " ($tol_band) is not a tolerance colour\n"
        unless exists $TOLERANCE{$tol_band};

    my $ohms = $value * 10 ** $MULTIPLIER{$mult_band};

    my %result = (
        value      => $ohms,
        tolerance  => $TOLERANCE{$tol_band},
        digits     => $digits,
        bands      => \@bands,
        multiplier => $MULTIPLIER{$mult_band},
    );

    if (@bands == 6) {
        my $tc = $bands[5];
        die "band 6 ($tc) is not a temperature coefficient colour\n"
            unless exists $TEMPCO{$tc};
        $result{tempco} = $TEMPCO{$tc};
    }
    return wantarray ? ($ohms, $TOLERANCE{$tol_band}) : \%result;
}

# The mantissa and the exponent for a value, in the form the bands carry: the
# mantissa has exactly as many digits as the resistor has significant bands.
sub _mantissa_exponent {
    my ($value, $digits) = @_;
    die "value must be positive\n" unless defined $value && $value > 0;
    my $exp = 0;
    my $top = 10 ** $digits;
    my $bottom = 10 ** ($digits - 1);
    while ($value >= $top)    { $value /= 10; $exp++ }
    while ($value < $bottom)  { $value *= 10; $exp-- }
    return ($value, $exp);
}

sub _digit_colour { my ($d) = @_; my ($name) = grep { $DIGIT{$_} == $d } keys %DIGIT; return $name }

sub _multiplier_colour {
    my ($exp) = @_;
    my ($name) = grep { $MULTIPLIER{$_} == $exp } keys %MULTIPLIER;
    die "no multiplier band for 10^$exp\n" unless defined $name;
    return $name;
}

sub _tolerance_colour {
    my ($tol) = @_;
    for my $name (sort keys %TOLERANCE) {
        return $name if abs($TOLERANCE{$name} - $tol) < 1e-12;
    }
    die "no tolerance band for $tol%\n";
}

sub encode {
    my ($value, %opt) = @_;
    my $tolerance = exists $opt{tolerance} ? $opt{tolerance} : 5;
    my $bands     = exists $opt{bands} ? $opt{bands} : 4;
    die "bands must be 4 or 5\n" unless $bands == 4 || $bands == 5;

    my $digits = $bands == 4 ? 2 : 3;
    my ($mantissa, $exp) = _mantissa_exponent($value, $digits);
    my $int = int($mantissa + 0.5);
    if ($int >= 10 ** $digits) { $int /= 10; $exp++ }

    my @out;
    for my $i (0 .. $digits - 1) {
        my $divisor = 10 ** ($digits - 1 - $i);
        push @out, _digit_colour(int($int / $divisor) % 10);
    }
    push @out, _multiplier_colour($exp);
    push @out, _tolerance_colour($tolerance);
    return @out;
}

sub e_series {
    my ($name) = @_;
    $name = defined $name ? uc $name : 'E12';
    die "unknown series $name (known: E6, E12, E24)\n" unless exists $E_SERIES{$name};
    return @{ $E_SERIES{$name} };
}

sub nearest {
    my ($value, $series) = @_;
    die "value must be positive\n" unless defined $value && $value > 0;
    my @mantissas = e_series($series);
    my $decade = 10 ** int(log($value) / log(10));
    my $best;
    for my $d ($decade / 10, $decade, $decade * 10) {
        for my $m (@mantissas) {
            my $candidate = $m * $d / 10;
            next if $candidate <= 0;
            $best = $candidate
                if !defined $best || abs($candidate - $value) < abs($best - $value);
        }
    }
    return $best;
}

# "4k7" -> 4700, "2M2" -> 2_200_000, "330R" -> 330, "0.5" -> 0.5
sub parse_value {
    my ($text) = @_;
    die "no value given\n" unless defined $text;
    $text =~ s/^\s+|\s+$//g;
    $text =~ s/[ΩΩ]//g;
    $text =~ s/ohms?//ig;
    $text =~ s/\s+//g;
    return undef if $text eq '';
    my %mult = (k => 1e3, K => 1e3, M => 1e6, G => 1e9, m => 1e-3, R => 1, r => 1);
    if ($text =~ /^([0-9]*\.?[0-9]+)([kKMGmRr])([0-9]*)$/) {
        my ($whole, $prefix, $frac) = ($1, $2, $3);
        my $number = $whole . ($frac ne '' ? ".$frac" : '');
        return $number * $mult{$prefix};
    }
    if ($text =~ /^([0-9]*\.?[0-9]+)$/) {
        return $1 + 0;
    }
    die "cannot read the value $text\n";
}

sub format_value {
    my ($ohms) = @_;
    die "value must be a number\n" unless defined $ohms && $ohms =~ /^-?[0-9.]+$/;
    my $abs = abs($ohms);
    my $suffix = '';
    my $shown = $ohms;
    if ($abs >= 1e9)      { $shown = $ohms / 1e9; $suffix = 'G' }
    elsif ($abs >= 1e6)   { $shown = $ohms / 1e6; $suffix = 'M' }
    elsif ($abs >= 1e3)   { $shown = $ohms / 1e3; $suffix = 'k' }
    my $text = sprintf('%.4g', $shown);
    $text =~ s/\.0+$//;
    return $suffix eq '' ? $text . ' Ω' : "$text $suffixΩ";
}

1;
