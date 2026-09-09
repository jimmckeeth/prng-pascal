unit Holon.LowDiscSeq.Core;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

uses
  SysUtils, Holon.LowDiscSeq.Interfaces;

// Combines AAxes into one point stream: each NextPoint call pulls one
// NextSample from every axis, in order. This is not specific to any one
// sequence family -- Halton hands it van der Corput axes; a future Sobol
// composite would hand it Sobol axes unchanged.
function NewPointStream(const AAxes: array of IQuasiRandomSequence): IQuasiRandomPointStream;

implementation

type
  { TQuasiRandomPointStream }
  TQuasiRandomPointStream = class(TInterfacedObject, IQuasiRandomPointStream)
  private
    FAxes: array of IQuasiRandomSequence;
  public
    constructor Create(const AAxes: array of IQuasiRandomSequence);
    function NextPoint: TQuasiRandomPoint;
  end;

constructor TQuasiRandomPointStream.Create(const AAxes: array of IQuasiRandomSequence);
var
  i: Integer;
begin
  inherited Create;
  if Length(AAxes) = 0 then
    raise Exception.Create('A point stream needs at least one axis');
  SetLength(FAxes, Length(AAxes));
  for i := 0 to High(AAxes) do
    FAxes[i] := AAxes[i];
end;

function TQuasiRandomPointStream.NextPoint: TQuasiRandomPoint;
var
  i: Integer;
begin
  Result := nil;
  SetLength(Result, Length(FAxes));
  for i := 0 to High(FAxes) do
    Result[i] := FAxes[i].NextSample;
end;

function NewPointStream(const AAxes: array of IQuasiRandomSequence): IQuasiRandomPointStream;
begin
  Result := TQuasiRandomPointStream.Create(AAxes);
end;

end.
