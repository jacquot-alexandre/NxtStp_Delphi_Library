unit NxtStp.ServerLibrary.LoginConstsTests;

interface
{$region 'uses'}
uses
  DUnitX.TestFramework;
{$endregion 'uses'}

type
  [TestFixture]
  LoginConstsTests = class
  public
  [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure CryptoKeysPathTest;
  end;

implementation
{$region 'uses'}
uses
  NxtStp.ServerLibrary.LoginConsts;
{$endregion 'uses'}

{$region 'LoginConstsTests'}

procedure LoginConstsTests.CryptoKeysPathTest;
begin
  assert.AreEqual('C:\Users\Public\Documents\NxtStpServer\Login\Keys', TLoginConsts.CryptoKeysPath);
end;

procedure LoginConstsTests.Setup;
begin
  //
end;

procedure LoginConstsTests.TearDown;
begin
 //
end;

{$endregion 'LoginConstsTests'}

initialization
  TDUnitX.RegisterTestFixture(LoginConstsTests);

end.
