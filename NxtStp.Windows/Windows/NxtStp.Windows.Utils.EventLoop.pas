unit NxtStp.Windows.Utils.EventLoop;

//https://stackoverflow.com/questions/12026951/using-vcl-ttimer-in-delphi-console-application

interface

uses
  Windows;

procedure EventLoop;

implementation

procedure EventLoop;
var
  Unicode: Boolean;
  Msg: TMsg;
begin
  while GetMessage(Msg, 0, 0, 0) do
  begin
    Unicode := (Msg.hwnd = 0) or IsWindowUnicode(Msg.hwnd);
    TranslateMessage(Msg);
    if Unicode then
      DispatchMessageW(Msg)
    else
      DispatchMessageA(Msg);
  end;
end;

end.
