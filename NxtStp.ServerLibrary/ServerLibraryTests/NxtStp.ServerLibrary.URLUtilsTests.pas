unit NxtStp.ServerLibrary.URLUtilsTests;

interface
{$region 'uses'}
uses
  DUnitX.TestFramework;
{$endregion 'uses'}

type
  [TestFixture]
  TURLUtilsTests = class
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    //Hello World!Привет мир!
    [Test]
    [TestCase('Test with empty string','1,')]
    [TestCase('Test with a string with no & seperator','2,incorrect string')]
    [TestCase('Test UserName value extraction', '3,UserName=ajacquot&Password=XXXX')]
    procedure TestBodyURLasStringToDictionary(TestId:integer; BodyURLasString:string);
  end;

implementation
{$region 'uses'}
uses
  NxtStp.ServerLibrary.LoginConst,
  NxtStp.ServerLibrary.URLUtils,
  NxtStp.ServerLibrary.ErrorMessages,
  System.Rtti,
  System.SysUtils,
  System.Generics.Collections;
{$endregion 'uses'}

{$region 'TURLUtilsTests'}
procedure TURLUtilsTests.Setup;
begin
end;

procedure TURLUtilsTests.TearDown;
begin
end;

procedure TURLUtilsTests.TestBodyURLasStringToDictionary(TestId:integer; BodyURLasString:string);
var
  errorMessage:TErrorMessages;
  keyValueDictionary : TDictionary<string, string>;
begin

  case (testId) of
    1: begin
       keyValueDictionary := TURLUtils.StringToDictionary(BodyURLasString, UserNameAndPasswordKeys, errorMessage);
       try
         assert.AreEqual(TErrorMessages.EmptyString, errorMessage);
       finally
         keyValueDictionary.Free;
       end;
    end;
    2: begin
       keyValueDictionary := TURLUtils.StringToDictionary(BodyURLasString, UserNameAndPasswordKeys, errorMessage);
       try
         assert.AreEqual(TErrorMessages.KeyNotFound, errorMessage);
       finally
          keyValueDictionary.Free;
       end;
    end;
    3: begin
       keyValueDictionary := TURLUtils.StringToDictionary(BodyURLasString, UserNameAndPasswordKeys, errorMessage);
       try
         assert.AreEqual(TErrorMessages.NoError, errorMessage);
         for var key in userNameAndPasswordKeys do
         begin
           var aReturnedValue : string;
           assert.IsTrue(keyValueDictionary.TryGetValue(key, aReturnedValue));
         end;

       finally
         keyValueDictionary.Free;
       end;
    end;
  end;
end;

{$endregion 'TURLUtilsTests'}

initialization
  TDUnitX.RegisterTestFixture(TURLUtilsTests);

end.
