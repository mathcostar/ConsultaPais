object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Consultar Pa'#237'ses (API REST)'
  ClientHeight = 379
  ClientWidth = 311
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pnlResultado: TPanel
    Left = 0
    Top = 153
    Width = 311
    Height = 226
    Align = alClient
    Anchors = [akLeft, akBottom]
    ShowCaption = False
    TabOrder = 1
    DesignSize = (
      311
      226)
    object lblResultadoNome: TLabel
      Left = 8
      Top = 6
      Width = 112
      Height = 15
      Anchors = [akLeft, akTop, akBottom]
      Caption = 'Nome oficial do Pa'#237's:'
    end
    object lblResultadoCapital: TLabel
      Left = 8
      Top = 56
      Width = 40
      Height = 15
      Anchors = [akLeft, akTop, akBottom]
      Caption = 'Capital:'
    end
    object lblResultadoRegiao: TLabel
      Left = 8
      Top = 106
      Width = 39
      Height = 15
      Anchors = [akLeft, akTop, akBottom]
      Caption = 'Regi'#227'o:'
    end
    object lblResultadoPopulacao: TLabel
      Left = 166
      Top = 106
      Width = 59
      Height = 15
      Anchors = [akLeft, akTop, akBottom]
      Caption = 'Popula'#231#227'o:'
    end
    object lblResultadoMoeda: TLabel
      Left = 8
      Top = 159
      Width = 40
      Height = 15
      Anchors = [akLeft, akTop, akBottom]
      Caption = 'Moeda:'
    end
    object lblBuscando: TLabel
      Left = 8
      Top = 204
      Width = 147
      Height = 15
      Anchors = [akLeft, akTop, akBottom]
      Caption = 'Localizando Pa'#237's, aguarde...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsItalic]
      ParentFont = False
      Visible = False
    end
    object edtResultadoNome: TEdit
      AlignWithMargins = True
      Left = 8
      Top = 22
      Width = 287
      Height = 23
      Anchors = [akLeft, akTop, akBottom]
      ReadOnly = True
      TabOrder = 0
    end
    object edtResultadoCapital: TEdit
      AlignWithMargins = True
      Left = 8
      Top = 70
      Width = 287
      Height = 23
      Anchors = [akLeft, akTop, akBottom]
      ReadOnly = True
      TabOrder = 1
    end
    object edtResultadoRegiao: TEdit
      AlignWithMargins = True
      Left = 8
      Top = 122
      Width = 129
      Height = 23
      Anchors = [akLeft, akTop, akBottom]
      ReadOnly = True
      TabOrder = 2
    end
    object edtResultadoPopulacao: TEdit
      AlignWithMargins = True
      Left = 166
      Top = 122
      Width = 129
      Height = 23
      Anchors = [akLeft, akTop, akBottom]
      ReadOnly = True
      TabOrder = 3
    end
    object edtResultadoMoeda: TEdit
      AlignWithMargins = True
      Left = 8
      Top = 175
      Width = 287
      Height = 23
      Anchors = [akLeft, akTop, akBottom]
      ReadOnly = True
      TabOrder = 4
    end
  end
  object pnlConsulta: TPanel
    Left = 0
    Top = 0
    Width = 311
    Height = 153
    Align = alTop
    Anchors = [akLeft, akRight]
    ShowCaption = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 94
      Top = 32
      Width = 131
      Height = 24
      Caption = 'Consultar Pa'#237's'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -20
      Font.Name = 'Roboto Bk'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object edtConsultarPais: TEdit
      Left = 8
      Top = 83
      Width = 193
      Height = 23
      BevelOuter = bvNone
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      TextHint = 'Informe o nome do Pa'#237's...'
      OnChange = edtConsultarPaisChange
    end
    object btnConsultar: TButton
      Left = 207
      Top = 82
      Width = 75
      Height = 25
      Caption = 'Consultar'
      Enabled = False
      TabOrder = 1
      OnClick = btnConsultarClick
    end
    object btnTimeOut: TButton
      Left = 189
      Top = 120
      Width = 106
      Height = 19
      Caption = 'Simular TimeOut'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsItalic]
      ParentFont = False
      TabOrder = 2
      OnClick = btnTimeOutClick
    end
  end
end
