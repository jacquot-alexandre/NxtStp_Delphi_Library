unit NxtStp.ServerLibrary.LoginConsts;

interface

//const ConstUserNameAndPasswordKeys : TArray<string> = ['UserName', 'Password'];

type
 TLoginConsts = class(TObject)
 private
   const
     ConstUserNameAndPasswordKeys : array of string = ['UserName', 'Password'];
     LoginSubPath:string = 'Login';
     KeysSubPath:string = 'Keys';
   class var
     FConstUserNameAndPasswordKeys: TArray<string>;
   class constructor Create;
   class destructor Destroy;
   class function Getname:TArray<string>; static;
   class function GetCryptoKeysPath:string; static;
 public
   class property UserNameAndPasswordKeys: TArray<string> read Getname;

   /// <summary>
   ///   Return cryp absolute path with the directory separator according to the plattform
   /// </summary>
   /// <remarks>
   /// C:\Users\Public\Documents\NxtStpServer\Login\Keys
   /// </remarks>
   class property CryptoKeysPath: string read GetCryptoKeysPath;
 end;


implementation

Uses
  System.IOUtils, NxtStp.ServerLibrary.Consts;


{ TLoginConst }


class constructor TloginConsts.Create;
begin
  for var key in ConstUserNameAndPasswordKeys do
  begin
    SetLength(FConstUserNameAndPasswordKeys, length(FConstUserNameAndPasswordKeys)+1);
    FConstUserNameAndPasswordKeys[High(FConstUserNameAndPasswordKeys)] := key;
  end;
end;

class destructor  TLoginConsts.Destroy;
begin
  for var I:= Low(FConstUserNameAndPasswordKeys) to High(FConstUserNameAndPasswordKeys) do
    SetLength(FConstUserNameAndPasswordKeys[I],0);
  SetLength(FConstUserNameAndPasswordKeys, 0);
end;

class function TLoginConsts.Getname:TArray<string>;
begin
  result := FConstUserNameAndPasswordKeys;
end;

class function TLoginConsts.GetCryptoKeysPath:string;
begin
   result:=TPath.GetSharedDocumentsPath
     +TPath.DirectorySeparatorChar+TConsts.ServerDocumentsFolder
     +TPath.DirectorySeparatorChar+LoginSubPath
     +TPath.DirectorySeparatorChar+KeysSubPath;
end;


end.
