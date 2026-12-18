unit t;
interface
implementation
function F(const S: string): Boolean;
var
  i: Integer;
begin
  i := 1;
  Result := i = 1;
end;
initialization
  Writeln(F('a'));
  Halt(3);
end.
