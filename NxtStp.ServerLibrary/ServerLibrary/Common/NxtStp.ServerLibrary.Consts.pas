unit NxtStp.ServerLibrary.Consts;

interface

Type
  TConsts = class(TObject)
  private
    const
      FServerDocumentsFolder = 'NxtStpServer';
  protected
    class function GetServerDocumentsFolder:string; static;
  public
     class property ServerDocumentsFolder:string read GetServerDocumentsFolder;
  end;

implementation

{ TConsts }

class function TConsts.GetServerDocumentsFolder: string;
begin
   result := 'NxtStpServer';
end;

end.
