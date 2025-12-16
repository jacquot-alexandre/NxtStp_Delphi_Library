unit NxtStp.ServerLibrary.URLUtils;

interface

uses
  System.Generics.Collections,
  NxtStp.ServerLibrary.ErrorMessages;

type
  /// <summary>
  ///  Used typically with forma data enctype="application/x-www-form-urlencoded"
  /// </summary>
  TURLUtils = class(TObject)
  private
    class function GetValueOfKeyValuePair(Key:string; KeyValuePair:string; out ErrorMessage:TErrormessages):string; static;
  public
    class function StringToDictionary(BodyURLasString:string; KeysArray : TArray<string>; out ErrorMessage:TErrorMessages):TDictionary<string, string>; static;
end;

implementation

uses
  System.Types,
  System.StrUtils,
  System.SysUtils;

class function TURLUtils.StringToDictionary(BodyURLasString: string; KeysArray : TArray<string>;  out ErrorMessage:TErrorMessages): TDictionary<string, string>;
var
  keyValuePairDynArray:TStringDynArray;
  aReturnedValue :string;
begin
  result := TDictionary<string, string>.Create;
  ErrorMessage := TErrorMessages.NoError;
  if BodyURLasString = '' then
  begin
    ErrorMessage := TErrorMessages.EmptyString;
    exit;
  end;
  keyValuePairDynArray := SplitString(BodyURLasString,'&');
  for var i:=Low(keyValuePairDynArray) to High(keyValuePairDynArray) do
  begin
    aReturnedValue := GetValueOfKeyValuePair(KeysArray[i], keyValuePairDynArray[i], ErrorMessage);
    if (ErrorMessage <> TErrorMessages.NoError) then
       exit;
    result.Add(KeysArray[i], aReturnedValue);
  end;

end;

class function TURLUtils.GetValueOfKeyValuePair(Key: string; KeyValuePair:string; out ErrorMessage: TErrormessages): string;
begin
  var keyeq :=Key+'=';
  if not(KeyValuePair.StartsWith(Key+'=')) then
  begin
    ErrorMessage := TErrorMessages.KeyNotFound;
    exit;
  end;
  result :=KeyValuePair.Remove(0,keyeq.Length);

end;

end.
