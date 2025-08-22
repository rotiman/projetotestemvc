object frmBase: TfrmBase
  Left = 0
  Top = 0
  Caption = 'Cadastro Base'
  ClientHeight = 600
  ClientWidth = 800
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 800
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    Color = clNavy
    ParentBackground = False
    TabOrder = 0
  end
  object pnlButtons: TPanel
    Left = 0
    Top = 41
    Width = 800
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object btnIncluir: TBitBtn
      Left = 8
      Top = 8
      Width = 75
      Height = 35
      Caption = '&Incluir'
      TabOrder = 0
      OnClick = btnIncluirClick
    end
    object btnAlterar: TBitBtn
      Left = 89
      Top = 8
      Width = 75
      Height = 35
      Caption = '&Alterar'
      TabOrder = 1
      OnClick = btnAlterarClick
    end
    object btnExcluir: TBitBtn
      Left = 170
      Top = 6
      Width = 75
      Height = 35
      Caption = '&Excluir'
      TabOrder = 2
      OnClick = btnExcluirClick
    end
    object btnPesquisar: TBitBtn
      Left = 251
      Top = 8
      Width = 75
      Height = 35
      Caption = '&Pesquisar'
      TabOrder = 3
      OnClick = btnPesquisarClick
    end
    object btnSair: TBitBtn
      Left = 717
      Top = 8
      Width = 75
      Height = 35
      Caption = '&Sair'
      TabOrder = 4
      OnClick = btnSairClick
    end
  end
  object PageControl: TPageControl
    Left = 0
    Top = 91
    Width = 800
    Height = 509
    ActivePage = tsCadastro
    Align = alClient
    TabOrder = 2
    OnChange = PageControlChange
    object tsConsulta: TTabSheet
      Caption = 'Consulta'
      object pnlPesquisa: TPanel
        Left = 0
        Top = 0
        Width = 792
        Height = 60
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblPesquisar: TLabel
          Left = 8
          Top = 8
          Width = 53
          Height = 15
          Caption = 'Pesquisar:'
        end
        object edtPesquisaCodigo: TEdit
          Left = 8
          Top = 29
          Width = 100
          Height = 23
          TabOrder = 0
        end
        object btnPesquisarCodigo: TBitBtn
          Left = 114
          Top = 29
          Width = 75
          Height = 23
          Caption = 'Por C'#243'digo'
          TabOrder = 1
          OnClick = btnPesquisarCodigoClick
        end
        object edtPesquisaDescricao: TEdit
          Left = 195
          Top = 29
          Width = 200
          Height = 23
          TabOrder = 2
        end
        object btnPesquisarDescricao: TBitBtn
          Left = 401
          Top = 29
          Width = 100
          Height = 23
          Caption = 'Por Descri'#231#227'o'
          TabOrder = 3
          OnClick = btnPesquisarDescricaoClick
        end
      end
      object DBGrid: TDBGrid
        Left = 0
        Top = 60
        Width = 792
        Height = 419
        Align = alClient
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        OnDblClick = DBGridDblClick
      end
    end
    object tsCadastro: TTabSheet
      Caption = 'Cadastro'
      ImageIndex = 1
      object pnlCadastro: TPanel
        Left = 0
        Top = 0
        Width = 792
        Height = 479
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object lblCodigo: TLabel
          Left = 16
          Top = 16
          Width = 42
          Height = 15
          Caption = 'C'#243'digo:'
        end
        object edtCodigo: TEdit
          Left = 16
          Top = 37
          Width = 100
          Height = 23
          TabOrder = 0
        end
      end
      object btnSalvar: TBitBtn
        Left = 630
        Top = 446
        Width = 75
        Height = 35
        Caption = '&Salvar'
        TabOrder = 1
        OnClick = btnSalvarClick
      end
      object btnCancelar: TBitBtn
        Left = 711
        Top = 446
        Width = 75
        Height = 35
        Caption = '&Cancelar'
        TabOrder = 2
        OnClick = btnCancelarClick
      end
    end
  end
end
