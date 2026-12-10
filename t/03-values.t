use strict;
use warnings;
use Test::More;
use Resistor::Decoder qw(parse_value format_value decode);

is(parse_value('4k7'), 4700, '4k7');
is(parse_value('2M2'), 2200000, '2M2');
is(parse_value('330R'), 330, '330R');
is(parse_value('330'), 330, '330');
is(parse_value('4.7k'), 4700, '4.7k');
is(parse_value('1m'), 0.001, '1m (milliohm)');
is(parse_value('47 Ω'), 47, 'with the ohm sign');
is(parse_value('10 ohms'), 10, 'with the word ohms');
ok(!defined parse_value('   '), 'blank is undef');
eval { parse_value('banana') };
like($@, qr/cannot read/, 'a word is rejected');

like(eval { decode('brown', 'black') ; 1 } ? '' : $@, qr/need 4, 5 or 6 bands/, 'two bands rejected');
eval { decode(qw(brown black red)) };
like($@, qr/need 4, 5 or 6 bands/, 'three bands rejected');
eval { decode(qw(pink black red gold)) };
like($@, qr/not a digit colour/, 'unknown digit colour rejected');
eval { decode(qw(brown black purple gold)) };
like($@, qr/not a multiplier colour/, 'unknown multiplier rejected');
eval { decode(qw(brown black red purple)) };
like($@, qr/not a tolerance colour/, 'unknown tolerance rejected');
eval { decode(qw(brown black red gold pink)) };
like($@, qr/not a tolerance colour/, 'an unknown tolerance band is rejected');
eval { decode(qw(brown black red gold brown pink)) };
like($@, qr/not a temperature coefficient colour/, 'an unknown temperature band is rejected');

done_testing;
