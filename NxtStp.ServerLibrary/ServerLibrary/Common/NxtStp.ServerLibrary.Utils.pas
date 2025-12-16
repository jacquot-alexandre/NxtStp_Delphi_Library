unit NxtStp.ServerLibrary.Utils;

interface

Type
  TUtils = class(TObject)
  private
  protected
  public
    class function DoesArrayContains(anArray: array of string; key: string):boolean;
    class function RemoveLineBreak(aStringWithLineBreak: string):string;
    class function DateTimeToUnix(dateTime : TDateTime):Int64;

end;

implementation

uses
  System.SysUtils;

{ TUtils }

class function TUtils.DateTimeToUnix(dateTime: TDateTime): Int64;
const
  unixStartDate = 25569.0; // 01/01/1970
  nbOfSecondInADay = 86400;
begin
  result := Round((dateTime - UnixStartDate) * nbOfSecondInADay);
end;

class function TUtils.DoesArrayContains(anArray: array of string; key: string): boolean;
begin
  result:=false;
  for var item in anArray do
  begin
    if item = key then
    begin
      result:=true;
      exit;
    end;
  end;
end;

class function TUtils.RemoveLineBreak(aStringWithLineBreak: string): string;
begin
   result := StringReplace(aStringWithLineBreak, sLineBreak, '', [rfReplaceAll]);
end;

end.
