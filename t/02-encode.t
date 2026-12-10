use strict;
use warnings;
use Test::More;
use Resistor::Decoder qw(encode decode nearest e_series);

# Encoding then decoding must give the value back for every value a 4-band part
# can carry: all 100 two-digit mantissas across six decades.
for my $decade (0 .. 5) {
    for my $mantissa (10 .. 99) {
        my $value = $mantissa * 10 ** $decade;
        my @bands = encode($value);
        my ($back) = decode(@bands);
        is($back, $value, "round trip $value -> @bands");
    }
}

# Five bands keep three digits.
for my $value (1000, 4700, 22000, 680000, 120) {
    my @bands = encode($value, bands => 5);
    my ($back) = decode(@bands);
    is($back, $value, "five-band round trip $value");
}

# Known encodings.
is_deeply([encode(1000)],  [qw(brown black red gold)],    '1000 -> brown black red gold');
is_deeply([encode(4700)],  [qw(yellow violet red gold)],  '4700 -> yellow violet red gold');
is_deeply([encode(10)],    [qw(brown black black gold)],  '10 -> brown black black gold');
is_deeply([encode(2200, bands => 5, tolerance => 1)],
          [qw(red red black brown brown)], '2200 five band, 1%');

# Preferred values.
my @e12 = e_series('E12');
is(scalar @e12, 12, 'E12 has 12 values per decade');
is(nearest(4800, 'E12'), 4700, '4800 is nearest to 4700 in E12');
is(nearest(5100, 'E24'), 5100, '5100 is an E24 value');
is(nearest(1000, 'E6'), 1000, '1000 is an E6 value');
is(nearest(3100, 'E12'), 3300, '3100 is nearest to 3300 in E12');
is(nearest(2900, 'E12'), 2700, '2900 is nearest to 2700 in E12');

done_testing;
