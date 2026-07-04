unit REST.PessoaController;

interface

uses
  Business.Contratos;

type

  TPessoaController = class
  private
    FService: IPessoaService;
  public
    constructor Create(const AService: IPessoaService);
    procedure RegistrarRotas;
  end;

implementation

uses
  System.SysUtils,
  System.Generics.Collections,
  Horse,
  DTO.Pessoa,
  DTO.Pessoa.Json,
  REST.Respostas,
  Business.Excecoes;

constructor TPessoaController.Create(const AService: IPessoaService);
begin
  inherited Create;
  FService := AService;
end;

function ObterId(const AReq: THorseRequest): Int64;
var
  Valor: string;
begin
  if not AReq.Params.TryGetValue('id', Valor) then
    raise EValidacao.Create('Parâmetro id ausente.');
  if not TryStrToInt64(Valor, Result) then
    raise EValidacao.Create('Parâmetro id inválido.');
end;

procedure TPessoaController.RegistrarRotas;
var
  Service: IPessoaService;
begin

  Service := FService;

  THorse.Get('/pessoas',
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    var
      Lista: TObjectList<TPessoaDTO>;
    begin
      Lista := Service.Listar;
      try
        TResposta.Json(Res, 200, TPessoaJson.ListaToJsonString(Lista));
      finally
        Lista.Free;
      end;
    end);

  THorse.Get('/pessoas/:id',
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    var
      Dto: TPessoaDTO;
    begin
      Dto := Service.ObterPorId(ObterId(Req));
      try
        TResposta.Json(Res, 200, TPessoaJson.PessoaToJsonString(Dto));
      finally
        Dto.Free;
      end;
    end);

  THorse.Post('/pessoas',
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    var
      Dto: TPessoaDTO;
      NovoId: Int64;
    begin
      Dto := TPessoaJson.PessoaFromJsonString(Req.Body);
      try
        NovoId := Service.Inserir(Dto);
        TResposta.Json(Res, 201, Format('{"idPessoa":%d}', [NovoId]));
      finally
        Dto.Free;
      end;
    end);

  THorse.Put('/pessoas/:id',
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    var
      Dto: TPessoaDTO;
    begin
      Dto := TPessoaJson.PessoaFromJsonString(Req.Body);
      try
        Service.Atualizar(ObterId(Req), Dto);
        TResposta.Json(Res, 200, '{"mensagem":"Pessoa atualizada."}');
      finally
        Dto.Free;
      end;
    end);

  THorse.Delete('/pessoas/:id',
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    begin
      Service.Excluir(ObterId(Req));
      TResposta.Json(Res, 200, '{"mensagem":"Pessoa removida."}');
    end);

  THorse.Post('/pessoas/lote',
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    var
      Lista: TObjectList<TPessoaDTO>;
      Resultado: TResultadoLote;
    begin
      Lista := TPessoaJson.ListaFromJsonString(Req.Body);
      try
        Resultado := Service.InserirLote(Lista);
        TResposta.Json(Res, 201, Format('{"inseridos":%d,"duplicados":%d}',
          [Resultado.Inseridos, Resultado.Duplicados]));
      finally
        Lista.Free;
      end;
    end);
end;

end.
