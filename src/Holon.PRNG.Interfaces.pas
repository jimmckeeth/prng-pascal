unit Holon.PRNG.Interfaces;

{$I Holon.PRNG.inc}

interface

type
  { IPRNG }
  // Interface every Holon.PRNG.* generator implements, alongside its existing
  // manual Create/.Free lifetime. Unlike Holon.LowDiscSeq.Interfaces (which
  // never exposes a .Free-able path), TCustomPRNG is a true TInterfacedObject:
  // a generator built and used only through Create/.Free never touches an
  // interface-typed variable, so its refcount stays inert and .Free behaves
  // exactly as before; a generator vended by Holon.PRNG.Provider is only ever
  // held as IPRNG and never manually freed. See Holon.PRNG.pas and CLAUDE.md's
  // Architecture section for the full rationale.
  IPRNG = interface
    ['{72DB3299-3F1D-49D8-BECC-FC3FD5BF97D8}']
    function Next: UInt32;
    procedure Randomize;
  end;

implementation

end.
