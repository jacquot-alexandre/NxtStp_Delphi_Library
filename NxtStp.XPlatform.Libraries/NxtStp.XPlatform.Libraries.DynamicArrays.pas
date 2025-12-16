unit NxtStp.XPlatform.Libraries.DynamicArrays;

interface

uses
  NxtStp.XPlatform.Types.StringTypes;

function DeleteOneElementInStringArray(var A: TStringArray; const Index: Cardinal):TStringArray;

implementation

function DeleteOneElementInStringArray(var A: TStringArray; const Index: Cardinal):TStringArray;
var
  ALength: Cardinal;
  i: Cardinal;
  B: TStringArray;
begin
  for var aElement in A do
  begin
    B := B +[aElement];
  end;

  ALength := Length(B);
  Assert(ALength > 0);
  Assert(Index < ALength);
  for i := Index + 1 to ALength - 1 do
    B[i - 1] := B[i];
  SetLength(B, ALength - 1);
  result := B;
end;

end.
