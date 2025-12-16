unit NxtStp.ServerLibrary.BodyUtils;

interface

uses
  System.Classes,
  NxtStp.ServerLibrary.ErrorMessages;

type
  TBodyUtils = class(TObject)
  public
    { public declarations }
     class function StreamToString(Stream:TStream) : string; static;
  end;

implementation
 uses  NetEncoding;


{ TBodyUtils }

class function TBodyUtils.StreamToString(Stream:TStream): string;
var
  bodyAsStringStream: TStringStream;
  bodyAsString: string;
begin
   bodyAsStringStream := TStringStream.Create('');
    try
      bodyAsStringStream.CopyFrom(Stream, 0);
      bodyAsString := bodyAsStringStream.DataString;
    finally
      bodyAsStringStream.Free;
    end;
    result := TNetEncoding.URL.Decode(bodyAsString);
end;



end.
