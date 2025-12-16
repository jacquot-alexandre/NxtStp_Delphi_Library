unit NxtStp.Xplatform.Libraries.ThreadSynchronization;

interface

uses
  System.SysUtils;

procedure ExecWithLock(const ALockObj: TObject; const AProc: TProc);

Type TThreadSafeConsole = class(TObject)
public
  procedure PrintTo(json : string);
  procedure Write(text:string);
  procedure Writeln(text: string);
end;




Type TConsoleMessage = class
  class function JSONStr(verb:string; text : string):string;
end;

implementation

{$region 'uses'}
uses
  System.Classes,
  System.JSON,
  System.JSON.Writers,
  System.JSON.Types;
{$endregion uses}

{$region 'ExecWithLock'}
//https://subscription.packtpub.com/book/application-development/9781785287428/5/ch05lvl1sec42/synchronizing-shared-resources-with-tmonitor
procedure ExecWithLock(const ALockObj: TObject; const AProc: TProc);
begin
  System.TMonitor.Enter(ALockObj);
  try
  AProc();
  finally
     System.TMonitor.Exit(ALockObj);
  end;
end;
{$endregion 'ExecWithLock'}

{$region 'TThreadSafeConsole'}
procedure TThreadSafeConsole.PrintTo(json: string);
var
  LJSONObject: TJSONObject;
  verb:string;
  text:string;
begin
  ExecWithLock(self, procedure
  begin
    LJSONObject := nil;
    try
      LJSONObject := TJSONObject.ParseJSONValue(json, false, false) as TJSONObject;
      if not(assigned(LJSONObject)) then
      begin
        exit;
      end;
      verb := LJSONObject.Values['verb'].ToString.Replace('"','');
      text := LJSONObject.Values['text'].ToString.Replace('"','');
      if (verb = 'write') then
      begin
        System.Write(text);
      end
      else if (verb = 'writeln' ) then
      begin
        System.Writeln(text);
        system.Writeln('Console thread ID: '+inttostr(TThread.CurrentThread.ThreadID))
      end;
    finally
      LJSONObject.Free;
    end;
  end);
end;

procedure TThreadSafeConsole.Write(text: string);
begin
  ExecWithLock(self, procedure
  begin
    System.Write(text);
  end);
end;

procedure TThreadSafeConsole.Writeln(text: string);
begin
  ExecWithLock(self, procedure
  begin
    System.Writeln(text);
  end);
end;
{$endregion 'TThreadSafeConsole'}

{$region 'TConsoleMessage'}
class function TConsoleMessage.JSONStr(verb, text: string): string;
begin
  result:='';
  var StringWriter := TStringWriter.Create();
  try
    var  Writer:= TJsonTextWriter.Create(StringWriter);
    try
      Writer.Formatting := TJsonFormatting.None;
      Writer.WriteStartObject;
      Writer.WritePropertyName('verb');
      Writer.WriteValue(verb);
      Writer.WritePropertyName('text');
      Writer.WriteValue(text);
      Writer.WriteEndObject;
      result := StringWriter.ToString;
    finally
      writer.Free;
    end;
  finally
    StringWriter.Free;
  end;
end;
{$endregion 'TConsoleMessage'}


end.
