unit REST.Middleware;

interface

procedure RegistrarTratamentoDeErro;

implementation

uses
  System.SysUtils,
  Horse,
  REST.Respostas,
  Business.Excecoes;

procedure RegistrarTratamentoDeErro;
begin
  THorse.Use(
    procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
    begin
      try
        Next();
      except

        // Controle de fluxo interno do Horse: precisa continuar propagando.
        on E: EHorseCallbackInterrupted do
          raise;
        on E: EValidacao do
          TResposta.Erro(Res, 400, E.Message);
        on E: ENaoEncontrado do
          TResposta.Erro(Res, 404, E.Message);
        on E: EConflito do
          TResposta.Erro(Res, 409, E.Message);
        on E: EArgumentException do
          TResposta.Erro(Res, 400, E.Message);
        on E: Exception do
          TResposta.Erro(Res, 500, 'Erro interno: ' + E.Message);
      end;
    end);
end;

end.
