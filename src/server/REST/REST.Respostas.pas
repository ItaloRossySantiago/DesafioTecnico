unit REST.Respostas;

interface

uses
  Horse;

type

  TResposta = class
  public
    class procedure Json(const ARes: THorseResponse; const AStatus: Integer;
      const AJson: string); static;
    class procedure Erro(const ARes: THorseResponse; const AStatus: Integer;
      const AMensagem: string); static;
  end;

implementation

uses
  System.JSON;

class procedure TResposta.Json(const ARes: THorseResponse; const AStatus: Integer;
  const AJson: string);
begin
  ARes.Status(AStatus)
      .ContentType('application/json; charset=utf-8')
      .Send(AJson);
end;

class procedure TResposta.Erro(const ARes: THorseResponse; const AStatus: Integer;
  const AMensagem: string);
var
  Obj: TJSONObject;
begin

  Obj := TJSONObject.Create;
  try
    Obj.AddPair('erro', AMensagem);
    Json(ARes, AStatus, Obj.ToJSON);
  finally
    Obj.Free;
  end;
end;

end.
