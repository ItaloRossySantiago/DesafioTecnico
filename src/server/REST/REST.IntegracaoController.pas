unit REST.IntegracaoController;

interface

uses
  Threads.CepIntegracao;

type

  TIntegracaoController = class
  private
    FService: ICepIntegracaoService;
  public
    constructor Create(const AService: ICepIntegracaoService);
    procedure RegistrarRotas;
  end;

implementation

uses
  System.SysUtils,
  System.JSON,
  Horse,
  REST.Respostas;

constructor TIntegracaoController.Create(const AService: ICepIntegracaoService);
begin
  inherited Create;
  FService := AService;
end;

procedure TIntegracaoController.RegistrarRotas;
var
  Service: ICepIntegracaoService;
begin
  Service := FService;

  THorse.Post('/integracao/cep',
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    var
      Resumo: TCepIntegracaoResultado;
      Obj: TJSONObject;
    begin
      Resumo := Service.AtualizarPendentes;

      Obj := TJSONObject.Create;
      try
        Obj.AddPair('processados', TJSONNumber.Create(Resumo.Processados));
        Obj.AddPair('sucesso', TJSONNumber.Create(Resumo.Sucesso));
        Obj.AddPair('falha', TJSONNumber.Create(Resumo.Falha));

        if Resumo.Erro <> '' then
          Obj.AddPair('erro', Resumo.Erro);
        TResposta.Json(Res, 200, Obj.ToJSON);
      finally
        Obj.Free;
      end;
    end);
end;

end.
