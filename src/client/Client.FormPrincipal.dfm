object FormPrincipal: TFormPrincipal
  Left = 0
  Top = 0
  Caption = 'Desafio Delphi - Cadastro de Pessoas'
  ClientHeight = 660
  ClientWidth = 980
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  TextHeight = 15
  object PainelCabecalho: TPanel
    Left = 0
    Top = 0
    Width = 980
    Height = 64
    Align = alTop
    BevelOuter = bvNone
    ParentBackground = False
    TabOrder = 0
    object LblTitulo: TLabel
      Left = 20
      Top = 10
      Width = 200
      Height = 25
      Caption = 'Cadastro de Pessoas'
      ParentFont = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
    end
    object LblSubtitulo: TLabel
      Left = 21
      Top = 38
      Width = 400
      Height = 15
      Caption = 'REST + JSON  |  FireDAC + PostgreSQL  |  Threads ViaCEP'
      ParentFont = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clSilver
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
    end
  end
  object PainelBotoes: TPanel
    Left = 0
    Top = 64
    Width = 980
    Height = 52
    Align = alTop
    BevelOuter = bvNone
    ParentBackground = False
    TabOrder = 1
    object BtnAtualizar: TButton
      Left = 8
      Top = 10
      Width = 140
      Height = 32
      Caption = 'Atualizar'
      TabOrder = 0
      OnClick = BtnAtualizarClick
    end
    object BtnNovo: TButton
      Left = 156
      Top = 10
      Width = 140
      Height = 32
      Caption = 'Novo'
      TabOrder = 1
      OnClick = BtnNovoClick
    end
    object BtnEditar: TButton
      Left = 304
      Top = 10
      Width = 140
      Height = 32
      Caption = 'Editar'
      TabOrder = 2
      OnClick = BtnEditarClick
    end
    object BtnExcluir: TButton
      Left = 452
      Top = 10
      Width = 140
      Height = 32
      Caption = 'Excluir'
      TabOrder = 3
      OnClick = BtnExcluirClick
    end
    object BtnLote: TButton
      Left = 600
      Top = 10
      Width = 140
      Height = 32
      Caption = 'Inserir Lote (50k)'
      TabOrder = 4
      OnClick = BtnLoteClick
    end
    object BtnCeps: TButton
      Left = 748
      Top = 10
      Width = 140
      Height = 32
      Caption = 'Atualizar CEPs'
      TabOrder = 5
      OnClick = BtnCepsClick
    end
  end
  object GradePessoas: TStringGrid
    Left = 0
    Top = 116
    Width = 980
    Height = 404
    Align = alClient
    BorderStyle = bsNone
    ColCount = 6
    DefaultRowHeight = 26
    DefaultDrawing = False
    FixedCols = 0
    RowCount = 2
    Options = [goRowSelect]
    TabOrder = 2
    OnDrawCell = GradePessoasDrawCell
  end
  object MemoLog: TMemo
    Left = 0
    Top = 520
    Width = 980
    Height = 140
    Align = alBottom
    BorderStyle = bsNone
    ParentFont = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Consolas'
    Font.Style = []
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 3
  end
end
