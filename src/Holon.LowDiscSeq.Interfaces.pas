unit Holon.LowDiscSeq.Interfaces;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

type
  // One point of a low-discrepancy sequence: one coordinate per axis, each
  // in [0, 1).
  TQuasiRandomPoint = array of Double;

  { IQuasiRandomSequence }
  // A single deterministic, index-driven axis of a low-discrepancy sequence.
  // Unlike Holon.PRNG.*'s generators there is no seed: NextSample always
  // returns the same value for the same Index, and successive calls advance
  // the index by one, starting from 1 -- index 0 degenerates to 0.0, which
  // low-discrepancy sequences conventionally skip.
  //
  // Lifetime is reference-counted, not manual: implementations descend from
  // TInterfacedObject and are constructed only via each unit's factory
  // function, which returns this interface type. Nothing in this family
  // ever exposes a concrete class for a caller to .Free -- mixing a
  // .Free-able reference and a refcounted one on the same instance is
  // exactly the hazard Holon.PRNG.Core's manual-lifetime design avoids by a
  // different route; this family avoids it by never creating that second
  // access path at all.
  IQuasiRandomSequence = interface
    ['{A505C2FF-A30B-4324-B1F3-0F372B769115}']
    function NextSample: Double;
    function GetIndex: UInt64;
    property Index: UInt64 read GetIndex;
  end;

  { IQuasiRandomPointStream }
  // Combines several IQuasiRandomSequence axes into one multi-dimensional
  // point stream, one coordinate per axis per call.
  IQuasiRandomPointStream = interface
    ['{F392BFCD-C67C-46F8-88A5-9130B11C05AB}']
    function NextPoint: TQuasiRandomPoint;
  end;

implementation

end.
