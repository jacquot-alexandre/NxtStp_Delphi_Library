unit NxtStp.XPlatform.Libraries.JOSEJWTLibWrapperUTests;

interface

uses
  System.DateUtils,
  DUnitX.TestFramework,
  NxtStp.XPlatform.Libraries.JOSEJWTLibWrapperU,
  NxtStp.ServerLibrary.JWTJSONBuilder;

type
  [TestFixture]
  TJOSEJWTLibWrapperTests = class
  private
    FJWTJSONBuilder : TJWTJSONBuilder;
    FJOSEJWTLibWrapper : TJOSEJWTLibWrapper;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure TestLoadCryptoKeys;
    [Test]
    procedure TestBuildJWT;
    [Test]
    procedure TestBuildJWS;
    [Test]
    procedure TestVerifyJWSAsString;
    [Test]
    procedure TestDeserializeToken;
  end;

implementation
uses
  CodesiteLogging,
  RTTI,
  System.SysUtils,
  NxtStp.ServerLibrary.LoginConsts,
  NxtStp.ServerLibrary.Utils,
  System.JSON;

procedure TJOSEJWTLibWrapperTests.Setup;
begin
  FJWTJSONBuilder := TJWTJSONBuilder.Create;
  FJOSEJWTLibWrapper := TJOSEJWTLibWrapper.Create;
end;

procedure TJOSEJWTLibWrapperTests.TearDown;
begin
  FJOSEJWTLibWrapper.Free;
  FJWTJSONBuilder.Free;
end;

procedure TJOSEJWTLibWrapperTests.TestLoadCryptoKeys;
begin
  var keyPair : TJOSEJWTLibWrapper.TKeyPair := FJOSEJWTLibWrapper.LoadCryptoKeys(TJOSEJWTLibWrapper.TAlgorithmID.HS256, false {keyBase64}, TLoginConsts.CryptoKeysPath);
  Assert.AreEqual('your-256-bit-secret', TUtils.RemoveLineBreak(FJOSEJWTLibWrapper.JWKKeyToString(keyPair.PrivateKey)));
end;

procedure TJOSEJWTLibWrapperTests.TestVerifyJWSAsString;
begin
 var header : string := FJWTJSONBuilder.Header;
  var claims : string := FJWTJSONBuilder.Claims;
  var jWT : TJOSEJWTLibWrapper.TJWT := FJOSEJWTLibWrapper.BuildJWT(header, claims);
  var keyPair : TJOSEJWTLibWrapper.TKeyPair := FJOSEJWTLibWrapper.LoadCryptoKeys(TJOSEJWTLibWrapper.TAlgorithmID.HS256, false {keyBase64}, TLoginConsts.CryptoKeysPath);
  var error : boolean;
  var jWS : TJOSEJWTLibWrapper.TJWS := FJOSEJWTLibWrapper.BuildJWS(jWT, keyPair, TJOSEJWTLibWrapper.TAlgorithmID.HS256, error);
  Assert.IsFalse(error);
  Assert.IsTrue(FJOSEJWTLibWrapper.VerifyJWSAsString(FJOSEJWTLibWrapper.JWSToString(jWS), keyPair.PublicKey, error));
end;

procedure TJOSEJWTLibWrapperTests.TestBuildJWT;
begin
  var header : string := FJWTJSONBuilder.Header;
  var claims : string := FJWTJSONBuilder.Claims;
  var jWT : TJOSEJWTLibWrapper.TJWT := FJOSEJWTLibWrapper.BuildJWT(header, claims);
  var iAtDateTimeLocalTime : TDateTime := jWT.Claims.IssuedAt;  //Local time
  var isssuedAtTimeInt64 :Int64 := 1516239022;
  //Unix date-and-time values are encoded as the number of seconds since midnight at the start of January 1, 1970.
  var expectedDateTimeUTC : TDateTime := UnixToDateTime(isssuedAtTimeInt64, true {UTC} );
  var expectedDateTimeLocalTime : TDateTime := UnixToDateTime(isssuedAtTimeInt64, false {Local time} );
  var secondUnixUTC : Int64 := TUtils.DateTimeToUnix(expectedDateTimeUTC);
  assert.AreEqual(isssuedAtTimeInt64, secondUnixUTC);   //UTC Unix Time
  assert.AreEqual(expectedDateTimeLocalTime, iAtDateTimeLocalTime);
  var expectedSubject : string := '1234567890';
  assert.AreEqual(expectedSubject, JWT.Claims.Subject);
  var actualAlgorithm : string := JWT.Header.Algorithm;
  assert.AreEqual(TRttiEnumerationType.GetName(TJOSEJWTLibWrapper.TAlgorithmId.HS256)  ,JWT.Header.Algorithm);
  assert.AreEqual('JWT', JWT.Header.HeaderType);
  var nameValue := JWT.Claims.JSON.Values['name'].Value;
  assert.AreEqual('John Doe', nameValue);
end;

procedure TJOSEJWTLibWrapperTests.TestDeserializeToken;
begin
  var header : string := FJWTJSONBuilder.Header;
  var claims : string := FJWTJSONBuilder.Claims;
  var jWT : TJOSEJWTLibWrapper.TJWT := FJOSEJWTLibWrapper.BuildJWT(header, claims);
  var keyPair : TJOSEJWTLibWrapper.TKeyPair := FJOSEJWTLibWrapper.LoadCryptoKeys(TJOSEJWTLibWrapper.TAlgorithmID.HS256, false {keyBase64}, TLoginConsts.CryptoKeysPath);
  var error : boolean;
  var jWS : TJOSEJWTLibWrapper.TJWS := FJOSEJWTLibWrapper.BuildJWS(jWT, keyPair, TJOSEJWTLibWrapper.TAlgorithmID.HS256, error);
  assert.IsFalse(error);
  var deserializedToken :string := FJOSEJWTLibWrapper.DeserializeToken(FJOSEJWTLibWrapper.JWSToString(jWS), keyPair.PrivateKey, error);
  assert.AreEqual('{"sub":"1234567890","name":"John Doe","iat":1516239022}', deserializedToken);
  var JSONValue : TJSONValue := TJSONObject.ParseJSONValue(deserializedToken);
  assert.IsNotNull(JSONValue is TJSONObject);
  var aJSONValueAsString : string;
  assert.IsTrue(JsonValue.TryGetValue('sub', aJSONValueAsString));
  assert.AreEqual('1234567890', aJSONValueAsString);
  assert.IsTrue(JsonValue.TryGetValue('name', aJSONValueAsString));
  assert.AreEqual('John Doe', aJSONValueAsString);
  assert.IsTrue(JsonValue.TryGetValue('iat', aJSONValueAsString));
  assert.AreEqual('1516239022', aJSONValueAsString);
end;

procedure TJOSEJWTLibWrapperTests.TestBuildJWS;
begin
  var header : string := FJWTJSONBuilder.Header;
  var claims : string := FJWTJSONBuilder.Claims;
  var jWT : TJOSEJWTLibWrapper.TJWT := FJOSEJWTLibWrapper.BuildJWT(header, claims);
  var keyPair : TJOSEJWTLibWrapper.TKeyPair := FJOSEJWTLibWrapper.LoadCryptoKeys(TJOSEJWTLibWrapper.TAlgorithmID.HS256, false {keyBase64}, TLoginConsts.CryptoKeysPath);
  var error : boolean;
  var jWS : TJOSEJWTLibWrapper.TJWS := FJOSEJWTLibWrapper.BuildJWS(jWT, keyPair, TJOSEJWTLibWrapper.TAlgorithmID.HS256, error);
  assert.IsTrue(jWS.VerifySignature);
  var actualEncodedHeader : string := FJOSEJWTLibWrapper.JWSHeaderToString(jWS);
  assert.AreEqual('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9', actualEncodedHeader);
  assert.AreEqual('eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ',FJOSEJWTLibWrapper.JWSPayloadToString(jWS));
  assert.AreEqual('WcCeHRRI0XZ462GgKTbeOozSrDx18tRmL-onhNY6V4I', FJOSEJWTLibWrapper.JWSSignatureToString(jWS));   //signature differs from demo??
  assert.AreEqual('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.WcCeHRRI0XZ462GgKTbeOozSrDx18tRmL-onhNY6V4I', FJOSEJWTLibWrapper.JWSToString(jWS))
end;

initialization
  TDUnitX.RegisterTestFixture(TJOSEJWTLibWrapperTests);

end.
