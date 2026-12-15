// Shared settings for every unit and program under samples/benchmark/cli/.
//
// Include ../pcg-pascal (https://github.com/jimmckeeth/pcg-pascal, checked out
// as a sibling of this repository) in the benchmark by removing the dot below,
// or leave it as is and define BENCH_PCG_PASCAL from the command line instead
// (fpc -dBENCH_PCG_PASCAL, or DCC_Define in the .dproj). Either way the unit
// search path must reach pcg-pascal/src; the bench projects already list
// ../../../../pcg-pascal/src, which is harmless when the directive is off.
{.$DEFINE BENCH_PCG_PASCAL}

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
// Generators rely on silent wraparound, and so do the checksum folds here.
{$Q-}{$R-}
