object FormEditorPessoa: TFormEditorPessoa
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Pessoa'
  ClientHeight = 524
  ClientWidth = 470
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object PainelTitulo: TPanel
    Left = 0
    Top = 0
    Width = 470
    Height = 44
    Align = alTop
    BevelOuter = bvNone
    ParentBackground = False
    TabOrder = 8
    object LblTitulo: TLabel
      Left = 20
      Top = 12
      Width = 120
      Height = 20
      Caption = 'Dados da Pessoa'
      ParentFont = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
    end
  end
  object LblNatureza: TLabel
    Left = 20
    Top = 64
    Width = 55
    Height = 15
    Caption = 'Natureza:'
  end
  object LblDocumento: TLabel
    Left = 20
    Top = 104
    Width = 28
    Height = 15
    Caption = 'CPF:'
  end
  object LblPrimeiro: TLabel
    Left = 20
    Top = 144
    Width = 82
    Height = 15
    Caption = 'Primeiro nome:'
  end
  object LblSegundo: TLabel
    Left = 20
    Top = 184
    Width = 63
    Height = 15
    Caption = 'Sobrenome:'
  end
  object LblCep: TLabel
    Left = 20
    Top = 224
    Width = 26
    Height = 15
    Caption = 'CEP:'
  end
  object LblDica: TLabel
    Left = 20
    Top = 414
    Width = 430
    Height = 28
    AutoSize = False
    Caption = ''
    WordWrap = True
    ParentFont = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clGray
    Font.Height = -11
    Font.Name = 'Segoe UI'
    Font.Style = []
  end
  object LblErro: TLabel
    Left = 20
    Top = 444
    Width = 430
    Height = 30
    AutoSize = False
    Caption = ''
    Visible = False
    WordWrap = True
    ParentFont = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clRed
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
  end
  object CbNatureza: TComboBox
    Left = 140
    Top = 61
    Width = 310
    Height = 23
    Style = csDropDownList
    TabOrder = 0
    OnChange = CbNaturezaChange
  end
  object EdDocumento: TMaskEdit
    Left = 140
    Top = 101
    Width = 310
    Height = 23
    EditMask = '999.999.999-99;0;_'
    TabOrder = 1
  end
  object EdPrimeiro: TEdit
    Left = 140
    Top = 141
    Width = 310
    Height = 23
    TabOrder = 2
  end
  object EdSegundo: TEdit
    Left = 140
    Top = 181
    Width = 310
    Height = 23
    TabOrder = 3
  end
  object EdCep: TMaskEdit
    Left = 140
    Top = 221
    Width = 310
    Height = 23
    EditMask = '99999-999;0;_'
    TabOrder = 4
    OnChange = EdCepChange
  end
  object GbEndereco: TGroupBox
    Left = 20
    Top = 256
    Width = 430
    Height = 152
    Caption = 'Endereco (ViaCEP)'
    TabOrder = 5
    object LblLogradouro: TLabel
      Left = 12
      Top = 26
      Width = 67
      Height = 15
      Caption = 'Logradouro:'
    end
    object LblBairro: TLabel
      Left = 12
      Top = 56
      Width = 37
      Height = 15
      Caption = 'Bairro:'
    end
    object LblCidade: TLabel
      Left = 12
      Top = 86
      Width = 43
      Height = 15
      Caption = 'Cidade:'
    end
    object LblUf: TLabel
      Left = 320
      Top = 86
      Width = 17
      Height = 15
      Caption = 'UF:'
    end
    object LblComplemento: TLabel
      Left = 12
      Top = 116
      Width = 80
      Height = 15
      Caption = 'Complemento:'
    end
    object EdLogradouro: TEdit
      Left = 118
      Top = 23
      Width = 298
      Height = 23
      ReadOnly = True
      TabStop = False
      TabOrder = 0
    end
    object EdBairro: TEdit
      Left = 118
      Top = 53
      Width = 298
      Height = 23
      ReadOnly = True
      TabStop = False
      TabOrder = 1
    end
    object EdCidade: TEdit
      Left = 118
      Top = 83
      Width = 190
      Height = 23
      ReadOnly = True
      TabStop = False
      TabOrder = 2
    end
    object EdUf: TEdit
      Left = 348
      Top = 83
      Width = 68
      Height = 23
      ReadOnly = True
      TabStop = False
      TabOrder = 3
    end
    object EdComplemento: TEdit
      Left = 118
      Top = 113
      Width = 298
      Height = 23
      ReadOnly = True
      TabStop = False
      TabOrder = 4
    end
  end
  object BtnSalvar: TButton
    Left = 262
    Top = 482
    Width = 90
    Height = 30
    Caption = 'Salvar'
    Default = True
    TabOrder = 6
    OnClick = BtnSalvarClick
  end
  object BtnCancelar: TButton
    Left = 360
    Top = 482
    Width = 90
    Height = 30
    Cancel = True
    Caption = 'Cancelar'
    ModalResult = 2
    TabOrder = 7
  end
end
