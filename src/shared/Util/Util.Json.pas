unit Util.Json;

interface

uses
  System.JSON;

type

  TJsonUtil = class
  public
    class function LerString(const AObj: TJSONObject; const AName: string): string; static;
    class function LerInt(const AObj: TJSONObject; const AName: string): Integer; static;
    class function LerInt64(const AObj: TJSONObject; const AName: string): Int64; static;
    class function DataParaIso(const AData: TDate): string; static;
    class function IsoParaData(const AValor: string): TDate; static;
  end;

implementation

uses
  System.SysUtils;

class function TJsonUtil.LerString(const AObj: TJSONObject; const AName: string): string;
var
  V: TJSONValue;
begin
  Result := '';
  if AObj = nil then
    Exit;
  V := AObj.GetValue(AName);
  if (V <> nil) and not (V is TJSONNull) then
    Result := V.Value;
end;

class function TJsonUtil.LerInt(const AObj: TJSONObject; const AName: string): Integer;
var
  V: TJSONValue;
begin
  Result := 0;
  if AObj = nil then
    Exit;
  V := AObj.GetValue(AName);
  if V is TJSONNumber then
    Result := TJSONNumber(V).AsInt
  else if V is TJSONString then
    Result := StrToIntDef(TJSONString(V).Value, 0);
end;

class function TJsonUtil.LerInt64(const AObj: TJSONObject; const AName: string): Int64;
var
  V: TJSONValue;
begin
  Result := 0;
  if AObj = nil then
    Exit;
  V := AObj.GetValue(AName);
  if V is TJSONNumber then
    Result := TJSONNumber(V).AsInt64
  else if V is TJSONString then
    Result := StrToInt64Def(TJSONString(V).Value, 0);
end;

class function TJsonUtil.DataParaIso(const AData: TDate): string;
begin
  Result := FormatDateTime('yyyy-mm-dd', AData);
end;

class function TJsonUtil.IsoParaData(const AValor: string): TDate;
var
  Ano, Mes, Dia: Integer;
  Data: TDateTime;
begin

  Result := 0;
  if Length(AValor) < 10 then
    Exit;
  Ano := StrToIntDef(Copy(AValor, 1, 4), 0);
  Mes := StrToIntDef(Copy(AValor, 6, 2), 0);
  Dia := StrToIntDef(Copy(AValor, 9, 2), 0);
  if (Ano < 1) or (Mes < 1) or (Dia < 1) then
    Exit;
  if TryEncodeDate(Ano, Mes, Dia, Data) then
    Result := Data;
end;

end.
