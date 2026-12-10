use strict;
use warnings;
use Test::More;
use File::Spec;
use FindBin qw($Bin);

my $script = File::Spec->catfile($Bin, '..', 'bin', 'resistor');
ok(-f $script, 'the resistor script exists');

sub run {
    my @args = @_;
    my $output = qx{$^X "$script" @args 2>&1};
    return ($output, $? >> 8);
}

my ($out, $code) = run('decode', 'brown', 'black', 'red', 'gold');
is($code, 0, 'decode exits 0');
like($out, qr/1 kΩ/, 'decode prints the value');

($out, $code) = run('decode', 'pink', 'black', 'red', 'gold');
isnt($code, 0, 'bad bands exit non-zero');
like($out, qr/not a digit colour/, 'bad bands explain themselves');

($out, $code) = run('encode', '4700');
is($code, 0, 'encode exits 0');
like($out, qr/yellow violet red gold/, 'encode prints the bands');

($out, $code) = run('encode', '4700', '--json');
is($code, 0, 'encode --json exits 0');
like($out, qr/"value":4700/, 'encode --json carries the value');
like($out, qr/"bands":\["yellow","violet","red","gold"\]/, 'encode --json carries the bands');

($out, $code) = run('nearest', '4800', '--series', 'E12');
is($code, 0, 'nearest exits 0');
like($out, qr/4.7 kΩ/, 'nearest finds 4.7k for 4800');

($out, $code) = run('value', '4k7');
is($code, 0, 'value exits 0');
like($out, qr/4.7 kΩ/, 'value reads 4k7');

($out, $code) = run('nonsense');
is($code, 2, 'an unknown command is a usage error');

done_testing;
