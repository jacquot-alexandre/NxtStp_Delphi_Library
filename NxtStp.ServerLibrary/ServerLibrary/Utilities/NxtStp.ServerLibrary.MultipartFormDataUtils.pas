unit NxtStp.ServerLibrary.MultipartFormDataUtils;

interface

uses
  NxtStp.ServerLibrary.ErrorMessages,
  System.Classes,
  System.SysUtils,
  System.Types, System.Generics.Collections;

type
  TMultipartFormData = class(TObject)
  private
    class function GetBoundayFromContentType(contentTypeAsString : string; out errorMessage:TErrorMessages):string;
    class function StringListToStringDynArray(stringList:TStringList): TStringDynArray;
    class function FilterStringDynArray(StringDynArray:TStringDynArray; FilterFunction : TFunc<string, boolean>):TStringDynArray;
    class function GetKeyValueBetweenStringsFromSubPart(subPart: string; string1:string; string2:string; out errorMessage: TErrorMessages):string;
  public
    class function StringToDictionary(bodyAsString:string; contentTypeAsString:string;  keysArray : TArray<string>; out errorMessage:TErrorMessages): TDictionary<string, string>;
end;


implementation

uses
  System.StrUtils,
  System.RegularExpressions,
  NxtStp.ServerLibrary.Utils;

{ TMultipartFormData }

class function TMultipartFormData.FilterStringDynArray(stringDynArray: TStringDynArray;
  FilterFunction: TFunc<string, boolean>): TStringDynArray;
begin
   for var aStr in StringDynArray do
   begin
     if FilterFunction(aStr) then
     begin
       SetLength(result, Length(result)+1);
       result[High(result)] := aStr;
     end;
   end;
end;

class function TMultipartFormData.GetBoundayFromContentType(
  contentTypeAsString: string; out errorMessage:TErrorMessages): string;
begin
  errorMessage := TErrorMessages.NoError;
  var keyValuePairDynArray:TStringDynArray := SplitString(contentTypeAsString, ';');
  if (length(keyValuePairDynArray) = 0) and not(keyValuePairDynArray[1].Contains('Boundary=')) then
  begin
    errorMessage := TErrorMessages.BadFormat;
    result :='';
    exit;
  end;
  keyValuePairDynArray := SplitString(keyValuePairDynArray[1], '=');
  if (length(keyValuePairDynArray) = 0)  then
  begin
    errorMessage := TErrorMessages.BadFormat;
    result :='';
    exit;
  end;
  errorMessage := TErrorMessages.NoError;
  result := keyValuePairDynArray[1];
end;


class function TMultipartFormData.GetKeyValueBetweenStringsFromSubPart(subPart: string; string1:string; string2:string; out errorMessage: TErrorMessages):string;
begin
  errorMessage := TErrorMessages.NoError;
  var regexpr : TRegEx := TRegEx.Create(string1+'(.*)'+string2,[roNone]);
  var match   : TMatch := regexpr.Match(subPart);
   if not match.Success then
  begin
    errorMessage := TErrorMessages.KeyNotFound;
    exit;
  end;
  result := match.Groups[1].Value;
end;

class function TMultipartFormData.StringListToStringDynArray(
  stringList: TStringList): TStringDynArray;
begin
  for var aStr in stringList do
  begin
      SetLength(result, Length(result)+1);
      result[High(result)] := aStr;
  end;
end;

class function TMultipartFormData.StringToDictionary(bodyAsString:string; contentTypeAsString:string;  keysArray : TArray<string>; out errorMessage:TErrorMessages): TDictionary<string, string>;
var
  bodyAsStringDynArray:TStringDynArray;
begin
  result := TDictionary<string, string>.Create;
  errorMessage := TErrorMessages.NoError;
  var bodyAsStringLineBreakRemoved: string := StringReplace(bodyAsString, sLineBreak, '', [rfReplaceAll]);
  var boundary: string := GetBoundayFromContentType(contentTypeAsString, errorMessage);
  if not(errorMessage = TErrorMessages.NoError) then
    exit;
  var bodyAslist := TStringList.Create;
  try
    bodyAslist.LineBreak := boundary;
    bodyAsList.Text := bodyAsStringLineBreakRemoved;
    bodyAsStringDynArray := StringListToStringDynArray(bodyAsList);
  finally
    bodyAslist.free;
  end;
  var subPartList :=
    FilterStringDynArray(bodyAsStringDynArray,
      function (item:string) : boolean
      Begin
        result:=item.Contains('Content-Disposition: form-data')
      end);
  if length(subPartList) = 0 then
  begin
    errorMessage := TErrorMessages.BadFormat;
    exit;
  end;
  for var subPart in subPartList do
  begin
      var keyValuePair :=  SplitString(GetKeyValueBetweenStringsFromSubPart(subPart, 'name="', '--', errorMessage),'"');
      if TUtils.DoesArrayContains(keysArray,keyValuePair[0]) then
      begin
         result.Add(keyValuePair[0], keyValuePair[1]);
      end;
  end;
  for var key in keysArray do
  begin
     if not(result.ContainsKey(key)) then
     begin
       errorMessage := TErrorMessages.KeyNotFound;
       exit;
     end;
  end;

end;

end.
