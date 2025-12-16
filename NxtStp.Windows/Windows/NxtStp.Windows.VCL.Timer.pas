unit NxtStp.Windows.VCL.Timer;

//https://stackoverflow.com/questions/12026951/using-vcl-ttimer-in-delphi-console-application

interface

uses
  SysUtils,
  Vcl.ExtCtrls;

type TArrayOfObject = array of TObject;
type TVarArgListProcedure = procedure(const args : TArrayOfObject);

type
  TEventHandlers = class
  private
    FVarArgListProcedure : TVarArgListProcedure;
    FArgList : TArrayOfObject;
  public
    procedure OnTimerTick(Sender : TObject);
    procedure SetupOnTimerProcedure(const argList : TArrayOfObject; const varArgListProcedure :TVarArgListProcedure);
  end;

Type TTimerRecord = record
private
var
  EventHandlers : TEventHandlers;
  Timer : TTimer;
public
  procedure Setup(interval: Integer; const argList : TArrayOfObject; const varArgListProcedure :TVarArgListProcedure);
  Procedure TearDown();
end;

implementation

{$region 'TEventHandlers'}

procedure TEventHandlers.OnTimerTick(Sender : TObject);
begin
  if assigned(FVarArgListProcedure) then
    FVarArgListProcedure(FArgList);
end;


procedure TEventHandlers.SetupOnTimerProcedure(const argList : TArrayOfObject; const varArgListProcedure :TVarArgListProcedure);
begin
  FArgList := argList;
  FVarArgListProcedure := varArgListProcedure;
end;

{$endregion 'TEventHandlers'}

{$region ' TTimerRecord'}

procedure TTimerRecord.Setup(interval: Integer; const argList : TArrayOfObject; const varArgListProcedure :TVarArgListProcedure);
begin
  EventHandlers := TEventHandlers.Create();
  EventHandlers.SetupOnTimerProcedure(argList, varArgListProcedure);
  Timer := TTimer.Create(nil);
  Timer.Enabled := false;
  Timer.Interval := interval;
  Timer.OnTimer := EventHandlers.OnTimerTick;
  Timer.Enabled := true;
end;

Procedure TTimerRecord.TearDown();
Begin
  Timer.Free;
End;

{$endregion ' TTimerRecord'}

end.
