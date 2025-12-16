unit NxtStp.ServerLibrary.JWTJSONBuilder;

interface

uses
  System.Classes,
  System.SysUtils,
  System.JSON.Builders,
  System.JSON.Writers;

Type
  TJWTJSONBuilder = class(TObject)
  private
    FJsonWriter: TJsonTextWriter;
    FJSONBuilder: TJSONObjectBuilder;
    FStringWriter: TTextWriter;
    FStringBuilder: TStringBuilder;
    procedure BuildJSON2Pairs(key1: string; value1: string; key2: string; value2: string; var Result: string);
    procedure BuildJSON3Pairs(key1, value1, key2, value2, key3: string; value3: Int64; var Result: string);
  public
    constructor Create; overload;
    destructor Destroy; override;
    function Header: string; overload;
    function Header(key1, value1, key2, value2: string) : string;  overload;
    function Claims:string; overload;

  end;

implementation

uses
  System.JSON.Types;


{ TJWTJSONBuilder }

function TJWTJSONBuilder.Claims: string;
begin
  BuildJSON3Pairs('sub', '1234567890', 'name', 'John Doe', 'iat', 1516239022,   result);
end;

constructor TJWTJSONBuilder.Create;
begin
  inherited Create;
  FStringBuilder := TStringBuilder.Create();
  FStringWriter := TStringWriter.Create(FStringBuilder);
  FJsonWriter := TJsonTextWriter.Create(FStringWriter);
  FJsonWriter.Formatting := TJsonFormatting.None;

end;

destructor TJWTJSONBuilder.Destroy;
begin
  FJsonWriter.Free;
  FStringWriter.Free;
  FStringBuilder.Free;
  inherited
end;

procedure TJWTJSONBuilder.BuildJSON2Pairs(key1: string; value1: string; key2: string; value2: string; var Result: string);
begin
  FStringBuilder.Clear;
  FJSONBuilder := TJSONObjectBuilder.Create(FJsonWriter);
  try
    FJSONBuilder.BeginObject.Add(key1, value1).Add(key2, value2).EndObject;
    result := FStringBuilder.ToString;
  finally
    FJSONBuilder.Free;
  end;
end;

procedure TJWTJSONBuilder.BuildJSON3Pairs(key1, value1, key2, value2, key3 : string; value3: Int64; var Result: string);
begin
  FStringBuilder.Clear;
  FJSONBuilder := TJSONObjectBuilder.Create(FJsonWriter);
  try
    FJSONBuilder.BeginObject.Add(key1, value1).Add(key2, value2).Add(key3, value3).EndObject;
    result := FStringBuilder.ToString;
  finally
    FJSONBuilder.Free;
  end;
end;

function TJWTJSONBuilder.Header: string;
begin
  BuildJSON2Pairs('alg', 'HS256', 'typ', 'JWT', result);
end;

function TJWTJSONBuilder.Header(key1, value1, key2, value2 : string): string;
begin
  BuildJSON2Pairs(key1, value1, key2, value2, Result);
end;

end.
