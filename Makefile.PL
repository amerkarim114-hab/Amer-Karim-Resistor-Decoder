use strict;
use warnings;
use ExtUtils::MakeMaker;

WriteMakefile(
    NAME             => 'Resistor::Decoder',
    VERSION_FROM     => 'lib/Resistor/Decoder.pm',
    ABSTRACT         => 'Read and write resistor colour bands, and find preferred values',
    AUTHOR           => 'Amer Karim',
    LICENSE          => 'mit',
    MIN_PERL_VERSION => '5.010',
    EXE_FILES        => ['bin/resistor'],
    PREREQ_PM        => {
        'Exporter'  => 0,
        'Test::More' => 0,
    },
    TEST_REQUIRES    => {
        'Test::More' => 0,
    },
    META_MERGE       => {
        resources => {
            repository => 'https://github.com/amerkarim114-hab/Amer-Karim-Resistor-Decoder',
        },
    },
);
