use strict;
use warnings;
use Test::More;

BEGIN { use_ok('Resistor::Decoder', qw(decode encode nearest parse_value format_value e_series)) }
use_ok('Resistor::Decoder');
can_ok('Resistor::Decoder', qw(decode encode nearest parse_value format_value e_series));
done_testing;
