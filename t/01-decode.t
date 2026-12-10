use strict;
use warnings;
use Test::More;
use Resistor::Decoder qw(decode format_value %DIGIT %MULTIPLIER %TOLERANCE);

# Known parts, read from their bands.
my @cases = (
    [ [qw(brown black red gold)],         1000,   5  ],
    [ [qw(yellow violet orange silver)],  47000,  10 ],
    [ [qw(red red black brown brown)],    2200,   1  ],
    [ [qw(orange orange orange gold)],    33000,  5  ],
    [ [qw(green blue black gold)],        56,     5  ],
    [ [qw(white white white gold)],       99_000_000_000, 5 ],
    [ [qw(black black black gold)],       0,      5  ],
    [ [qw(brown black black silver)],     10,     10 ],
    [ [qw(brown black green gold)],       1000000, 5 ],
    [ [qw(violet green black gold)],      75,     5  ],
);
for my $case (@cases) {
    my ($bands, $want_value, $want_tol) = @$case;
    my ($value, $tol) = decode(@$bands);
    is($value, $want_value, join(' ', @$bands) . " = $want_value ohms");
    is($tol, $want_tol, join(' ', @$bands) . " tolerance $want_tol%");
}

# A five-band part carries three significant digits.
my $five = decode(qw(brown red black black brown));
is($five->{value}, 120, 'five bands: brown red black = 120 ohms');
is($five->{digits}, 3, 'five bands: three significant digits');

# A six-band part adds the temperature coefficient.
my $six = decode(qw(brown black black brown brown brown));
is($six->{value}, 1000, 'six bands: 1000 ohms');
is($six->{tempco}, 100, 'six bands: 100 ppm/K');

# Every digit colour decodes to its own digit in the first band.
for my $colour (sort keys %DIGIT) {
    # Two significant digits, so the first band is the tens digit.
    my ($value) = decode($colour, 'black', 'black', 'gold');
    is($value, $DIGIT{$colour} * 10, "first band $colour");
}

# Formatting.
is(format_value(4700), '4.7 kΩ', 'format 4700');
is(format_value(330), '330 Ω', 'format 330');
is(format_value(2200000), '2.2 MΩ', 'format 2.2M');

done_testing;
