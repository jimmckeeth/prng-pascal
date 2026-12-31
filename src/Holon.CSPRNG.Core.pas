unit Holon.CSPRNG.Core;

{$I Holon.PRNG.inc}

interface

type
  { TCustomCSPRNG }
  // Base class for the cryptographic generators. A sibling of TCustomPRNG, not
  // a descendant: these take keys and seed blocks far wider than one UInt64, so
  // there is deliberately no shared SetSeed -- each concrete class validates and
  // stores its own key material in its own constructors.
  //
  // Manual lifetime, like the classic TCustomPRNG path: the creator frees it.
  // Not an IPRNG and not reference counted, so the TInterfacedObject hazard in
  // CLAUDE.md cannot arise here.
  TCustomCSPRNG = class abstract
  public
    function Next: UInt32; virtual; abstract;
  end;

implementation

end.
