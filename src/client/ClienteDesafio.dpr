program ClienteDesafio;

uses
  Vcl.Forms,
  Client.FormPrincipal in 'Client.FormPrincipal.pas' ,
  Client.EditorPessoa in 'Client.EditorPessoa.pas' ,
  Client.ApiPessoa in 'Client.ApiPessoa.pas',
  Client.Tema in 'Client.Tema.pas',
  Client.GeradorDados in 'Client.GeradorDados.pas',
  DTO.Pessoa in '..\shared\DTO\DTO.Pessoa.pas',
  DTO.Pessoa.Json in '..\shared\DTO\DTO.Pessoa.Json.pas',
  Util.Json in '..\shared\Util\Util.Json.pas',
  Util.Texto in '..\shared\Util\Util.Texto.pas',
  Util.Documento in '..\shared\Util\Util.Documento.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormPrincipal, FormPrincipal);
  Application.Run;
end.
