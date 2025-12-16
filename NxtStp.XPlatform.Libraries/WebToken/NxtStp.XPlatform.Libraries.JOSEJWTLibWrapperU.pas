unit NxtStp.XPlatform.Libraries.JOSEJWTLibWrapperU;

interface
uses
  JOSE.Core.JWA,
  JOSE.Core.JWK,
  JOSE.Types.Bytes,
  JOSE.Core.JWT,
  JOSE.Core.JWS;

/// <summary>
///   Wrap <see href="https://github.com/paolo-rossi/delphi-jose-jwt">Delphi Jose Library</see>
/// </summary>
type
  TJOSEJWTLibWrapper = class(TObject)
  public
    Type
      TAlgorithmId = TJOSEAlgorithmId;
      TKeyPair = JOSE.Core.JWK.TKeyPair;
      TJWT = JOSE.Core.JWT.TJWT;
      TJWS = JOSE.Core.JWS.TJWS;
  private
    /// <summary>
    ///   Generate a cryptographic key pair
    /// </summary>
    /// <param name="cryptoAlgorithm">
    ///  the cryptographic algorithm
    /// </param>
    function GenerateKeyPair(cryptoAlgorithm: TAlgorithmID; keyBase64:boolean; privateKey, publicKey:string): TKeyPair;
  public
    function LoadCryptoKeys(cryptoAlgorithm: TAlgorithmID; keyBase64 : boolean; keysDir:string): TKeyPair;
    function BuildJWT(headerAsJSONString, claimsAsJSONString:string):TJWT;
    function BuildJWS(jWT:TJWT; keyPair:TKeyPair; cryptoAlgorithm: TAlgorithmID; var error:boolean):TJWS;
    function JWSToString(jWS:TJWS):string;
    function VerifyJWSAsString(jWSAsString:string; publicKey:TJWK; var error:boolean):Boolean;
    function DeserializeToken(aCompactTokenString : string; aCryptoKey : TJWK; var error:boolean):string;
    function JWKKeyToString(key:TJWK):string;
    function JWSHeaderToString(jWS:TJWS):string;
    function JWSPayloadToString(jWS:TJWS):string;
    function JWSSignatureToString(jWS:TJWS):string;
  end;

implementation

uses
 System.SysUtils,
 System.IOUtils,
 System.Classes,
 JOSE.Encoding.Base64,
 JOSE.Types.JSON,
 JOSE.Core.Builder;

{ TJOSEJWTLibWrapper }

function TJOSEJWTLibWrapper.BuildJWS(jWT: TJWT; keyPair: TKeyPair;
  cryptoAlgorithm: TAlgorithmID; var error:boolean): TJWS;
begin
  error:=false;
  result:=nil;
  try
    if Assigned(jWT.Header.JSON) and Assigned(jWT.Claims.JSON) then
    begin
      result := TJWS.Create(jWT);
      try
      result.SkipKeyValidation := True;
      result.Sign(keyPair.PrivateKey, cryptoAlgorithm);
      except
        result.Free;
      end;
    end
    else
    begin
      error:=true;
    end;
  except
    on E: Exception do
    begin
      error:=true;
    end;
  end;
end;

function TJOSEJWTLibWrapper.BuildJWT(headerAsJSONString,
  claimsAsJSONString: string): TJWT;
begin
   result := TJWT.Create(TJWTClaims);
   result.Header.JSON.Free;
   result.Header.JSON := TJSONObject(TJSONObject.ParseJSONValue(headerAsJSONString));

   result.Claims.JSON.Free;
   result.Claims.JSON := TJSONObject(TJSONObject.ParseJSONValue(claimsAsJSONString));
end;

function TJOSEJWTLibWrapper.DeserializeToken(aCompactTokenString: string;
  aCryptoKey: TJWK; var error:boolean): string;
var
  LToken: TJWT;
begin
  LToken := TJOSE.DeserializeCompact(aCryptoKey.Key, aCompactTokenString);
  try
    if Assigned(LToken) then
      result := LToken.Claims.JSON.ToJSON
    else
      error:=true;
  finally
    LToken.Free;
  end;
end;

function TJOSEJWTLibWrapper.GenerateKeyPair(cryptoAlgorithm: TAlgorithmID; keyBase64:boolean; privateKey, publicKey:string): TKeyPair;
begin
  Result := TKeyPair.Create;
  case cryptoAlgorithm of
    TJOSEAlgorithmId.HS256,
    TJOSEAlgorithmId.HS384,
    TJOSEAlgorithmId.HS512:
    begin
      if not(privateKey.Equals(publicKey)) then
        raise Exception.Create('Cryptographic algorithm of type HSXXX must have symetric keys');
      if keyBase64 then
        Result.PrivateKey.Key := TBase64.Decode(privateKey)
      else
        Result.PrivateKey.Key := privateKey;
      Result.PublicKey.Key := Result.PrivateKey.Key;
    end;
    TJOSEAlgorithmId.RS256,
    TJOSEAlgorithmId.RS384,
    TJOSEAlgorithmId.RS512:
    begin
      Result.PrivateKey.Key := privateKey;
      Result.PublicKey.Key := publicKey;
    end;
    TJOSEAlgorithmId.ES256,
    TJOSEAlgorithmId.ES256K,
    TJOSEAlgorithmId.ES384,
    TJOSEAlgorithmId.ES512:
    begin
      Result.PrivateKey.Key := privateKey;
      Result.PublicKey.Key := publicKey;
    end;
  end;
end;

function TJOSEJWTLibWrapper.JWSHeaderToString(jWS: TJWS): string;
begin
  result:=JWS.Header.AsString;
end;

function TJOSEJWTLibWrapper.JWSPayloadToString(jWS: TJWS): string;
begin
  result := jWS.Payload.AsString;
end;

function TJOSEJWTLibWrapper.JWSSignatureToString(jWS: TJWS): string;
begin
  result := jWS.Signature.AsString;
end;

function TJOSEJWTLibWrapper.JWSToString(jWS: TJWS): string;
begin
  result:=jWS.Header.AsString+'.'+jWS.Payload.AsString+'.'+jWS.Signature.AsString;
end;

function TJOSEJWTLibWrapper.LoadCryptoKeys(cryptoAlgorithm: TAlgorithmID; keyBase64 : boolean; keysDir:string): TKeyPair;
var
  LFileName: string;
  LPrefix: string;
  privateKeyAsStringList : TStringList;
  publicKeyAsStringList : TStringList;
begin
  privateKeyAsStringList := TStringList.Create;
  publicKeyAsStringList := TStringList.Create;
  try
    case cryptoAlgorithm of
      TJOSEAlgorithmId.HS256..TJOSEAlgorithmId.HS512:
      begin
        LPrefix := LowerCase(cryptoAlgorithm.AsString);
        LFileName := TPath.Combine(keysDir, LPrefix + '.key');
        privateKeyAsStringList.LoadFromFile(LFileName);
        publicKeyAsStringList.Assign(privateKeyAsStringList);
      end;
      TJOSEAlgorithmId.RS256..TJOSEAlgorithmId.RS512:
      begin
        LPrefix := 'rsa';
        LFileName := TPath.Combine(keysDir, LPrefix + '-private.pem');
        privateKeyAsStringList.LoadFromFile(LFileName);
        LFileName := TPath.Combine(keysDir, LPrefix + '-public.pem');
        publicKeyAsStringList.LoadFromFile(LFileName);
      end;
      TJOSEAlgorithmId.ES256..TJOSEAlgorithmId.ES512:
      begin
        LPrefix := LowerCase(cryptoAlgorithm.AsString);
        LFileName := TPath.Combine(keysDir, LPrefix + '-private.pem');
        privateKeyAsStringList.LoadFromFile(LFileName);
        LFileName := TPath.Combine(keysDir, LPrefix + '-public.pem');
        publicKeyAsStringList.LoadFromFile(LFileName);
      end;
    end;
    result := GenerateKeyPair(cryptoAlgorithm, keyBase64, privateKeyAsStringList.Text, publicKeyAsStringList.Text);
  finally
    privateKeyAsStringList.Free;
    publicKeyAsStringList.Free;
  end;

end;

function TJOSEJWTLibWrapper.JWKKeyToString(key: TJWK): string;
begin
   result := key.Key.AsString;
end;

function TJOSEJWTLibWrapper.VerifyJWSAsString(jWSAsString: string;
  publicKey: TJWK; var error:boolean): Boolean;
  var
  LToken: TJWT;
  LSigner: TJWS;
begin
  error:=false;
  try
    LToken := TJWT.Create;
    try
      LSigner := TJWS.Create(LToken);
      LSigner.SkipKeyValidation := True;
      try
        LSigner.SetKey(publicKey);
        LSigner.CompactToken := jWSAsString;
        LSigner.VerifySignature;
      finally
        LSigner.Free;
      end;
      result := LToken.Verified;
    finally
      LToken.Free;
    end;
  except
    on E: Exception do
    begin
      error:=true;
      result:=false;
    end;
  end;
end;

end.
