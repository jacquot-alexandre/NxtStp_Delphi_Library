unit NxtStp.ServerLibrary.JSWJSONBuilderTests;

interface
{$region 'uses'}
uses
  DUnitX.TestFramework,
  NxtStp.ServerLibrary.JWTJSONBuilder;
{$endregion 'uses'}

type
  [TestFixture]
  TJSWJSONBuilderTests = class
  private
    FJWTJSONBuilder : TJWTJSONBuilder;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure TestHeader;
    [Test]
    procedure TestClaims;
  end;

implementation

{$region 'uses'}
uses
  codesiteLogging;
{$endregion 'uses'}

{$region 'TJSWJSONBuilderTests'}

procedure TJSWJSONBuilderTests.Setup;
begin
  FJWTJSONBuilder := TJWTJSONBuilder.Create;
end;

procedure TJSWJSONBuilderTests.TearDown;
begin
  FJWTJSONBuilder.Free;
end;

procedure TJSWJSONBuilderTests.TestClaims;
begin
    Assert.AreEqual('{"sub":"1234567890","name":"John Doe","iat":1516239022}', FJWTJSONBuilder.Claims);
end;

procedure TJSWJSONBuilderTests.TestHeader;
begin
  Assert.AreEqual('{"alg":"HS256","typ":"JWT"}',FJWTJSONBuilder.Header);
  Assert.AreEqual('{"alg":"HS256","typ":"JWT"}',FJWTJSONBuilder.Header('alg', 'HS256', 'typ', 'JWT'));
end;

{$endregion 'TJSWJSONBuilderTests'}

initialization
  TDUnitX.RegisterTestFixture(TJSWJSONBuilderTests);

end.
