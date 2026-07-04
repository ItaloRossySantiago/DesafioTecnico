program ServidorDesafio;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.IniFiles,
  FireDAC.ConsoleUI.Wait,
  Horse,
  Util.Texto in '..\shared\Util\Util.Texto.pas',
  Util.Documento in '..\shared\Util\Util.Documento.pas',
  Util.Json in '..\shared\Util\Util.Json.pas',
  DTO.Pessoa in '..\shared\DTO\DTO.Pessoa.pas',
  DTO.Pessoa.Json in '..\shared\DTO\DTO.Pessoa.Json.pas',
  Model.Natureza in 'Model\Model.Natureza.pas',
  Model.Endereco in 'Model\Model.Endereco.pas',
  Model.Pessoa in 'Model\Model.Pessoa.pas',
  Model.PessoaFactory in 'Model\Model.PessoaFactory.pas',
  Data.Contratos in 'Data\Data.Contratos.pas',
  Data.Conexao in 'Data\Data.Conexao.pas',
  Data.PessoaRepositorio in 'Data\Data.PessoaRepositorio.pas',
  Data.IntegracaoRepositorio in 'Data\Data.IntegracaoRepositorio.pas',
  Data.UnidadeTrabalho in 'Data\Data.UnidadeTrabalho.pas',
  Business.Excecoes in 'Business\Business.Excecoes.pas',
  Business.Contratos in 'Business\Business.Contratos.pas',
  Business.PessoaMapper in 'Business\Business.PessoaMapper.pas',
  Business.PessoaService in 'Business\Business.PessoaService.pas',
  Threads.ViaCepClient in 'Threads\Threads.ViaCepClient.pas',
  Threads.CepIntegracao in 'Threads\Threads.CepIntegracao.pas',
  REST.Respostas in 'REST\REST.Respostas.pas',
  REST.Middleware in 'REST\REST.Middleware.pas',
  REST.PessoaController in 'REST\REST.PessoaController.pas',
  REST.IntegracaoController in 'REST\REST.IntegracaoController.pas';

var
  Config: TConfigBanco;
  ConexaoFactory: IConexaoFactory;
  UowFactory: IUnidadeTrabalhoFactory;
  ViaCep: IViaCepClient;
  PessoaService: IPessoaService;
  IntegracaoService: ICepIntegracaoService;
  PessoaController: TPessoaController;
  IntegracaoController: TIntegracaoController;
  IniPath: string;
  Ini: TIniFile;
  ViaCepBaseUrl: string;
  ViaCepConnMs, ViaCepReadMs, ViaCepThreads: Integer;
begin
  try
    IniPath := ExtractFilePath(ParamStr(0)) + 'server.ini';
    Config := TConexaoFactory.CarregarConfig(IniPath);
    TConexaoFactory.ConfigurarLibPQ(Config.LibPQ);

    Ini := TIniFile.Create(IniPath);
    try
      ViaCepBaseUrl := Ini.ReadString('ViaCep', 'BaseUrl', 'http://viacep.com.br/ws/');
      ViaCepConnMs := Ini.ReadInteger('ViaCep', 'ConnectTimeoutMs', 4000);
      ViaCepReadMs := Ini.ReadInteger('ViaCep', 'ReadTimeoutMs', 8000);
      ViaCepThreads := Ini.ReadInteger('ViaCep', 'Threads', 8);
    finally
      Ini.Free;
    end;

    ConexaoFactory := TConexaoFactory.Create(Config);
    UowFactory := TUnidadeTrabalhoFactory.Create(ConexaoFactory);
    ViaCep := TViaCepClient.Create(ViaCepBaseUrl, ViaCepConnMs, ViaCepReadMs);
    PessoaService := TPessoaService.Create(UowFactory);
    IntegracaoService := TCepIntegracaoService.Create(UowFactory, ViaCep,
      ViaCepThreads);

    PessoaController := TPessoaController.Create(PessoaService);
    IntegracaoController := TIntegracaoController.Create(IntegracaoService);
    try
      RegistrarTratamentoDeErro;
      PessoaController.RegistrarRotas;
      IntegracaoController.RegistrarRotas;

      Writeln('Servidor REST ouvindo em http://localhost:9000');
      Writeln('Plataforma do executavel: ' +
        {$IFDEF WIN64}'Win64 (x64)'{$ELSE}'Win32 (x86)'{$ENDIF});
      if Config.LibPQ <> '' then
        Writeln('libpq configurada: ' + Config.LibPQ)
      else
        Writeln('libpq: sem caminho no server.ini (LibPQ64/LibPQ32) - usando busca padrao do Windows');
      Writeln('Pressione Ctrl+C para encerrar.');
      THorse.Listen(9000);
    finally
      IntegracaoController.Free;
      PessoaController.Free;
    end;
  except
    on E: Exception do
      Writeln('Falha ao iniciar o servidor: ', E.ClassName, ': ', E.Message);
  end;
end.
