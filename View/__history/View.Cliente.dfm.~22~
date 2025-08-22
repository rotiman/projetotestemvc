inherited frmCliente: TfrmCliente
  Caption = 'Cadastro de Clientes'
  ClientHeight = 470
  ClientWidth = 1136
  WindowState = wsMaximized
  StyleElements = [seFont, seClient, seBorder]
  ExplicitWidth = 1152
  ExplicitHeight = 509
  TextHeight = 15
  inherited pnlTop: TPanel
    Width = 1136
    StyleElements = [seFont, seClient, seBorder]
    ExplicitWidth = 1136
  end
  inherited pnlButtons: TPanel
    Width = 1136
    StyleElements = [seFont, seClient, seBorder]
    ExplicitWidth = 1136
    inherited btnSair: TBitBtn
      Left = 357
      Top = 9
      ExplicitLeft = 357
      ExplicitTop = 9
    end
  end
  inherited PageControl: TPageControl
    Width = 1136
    Height = 379
    ActivePage = tsConsulta
    ExplicitWidth = 1136
    ExplicitHeight = 379
    inherited tsConsulta: TTabSheet
      ExplicitWidth = 1128
      ExplicitHeight = 349
      inherited pnlPesquisa: TPanel
        Width = 1128
        StyleElements = [seFont, seClient, seBorder]
        ExplicitWidth = 1128
        inherited lblPesquisar: TLabel
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited edtPesquisaCodigo: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited edtPesquisaDescricao: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
      end
      inherited DBGrid: TDBGrid
        Width = 1128
        Height = 289
        DataSource = DataSource
      end
    end
    inherited tsCadastro: TTabSheet
      ExplicitWidth = 1128
      ExplicitHeight = 349
      object lblNome: TLabel [0]
        Left = 16
        Top = 56
        Width = 33
        Height = 15
        Caption = 'Nome'
      end
      object lblCidade: TLabel [1]
        Left = 16
        Top = 96
        Width = 37
        Height = 15
        Caption = 'Cidade'
      end
      object lblUF: TLabel [2]
        Left = 280
        Top = 96
        Width = 14
        Height = 15
        Caption = 'UF'
      end
      inherited pnlCadastro: TPanel
        Width = 1128
        Height = 349
        StyleElements = [seFont, seClient, seBorder]
        ExplicitWidth = 1128
        ExplicitHeight = 349
        inherited lblCodigo: TLabel
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited edtCodigo: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
      end
      inherited btnSalvar: TBitBtn
        Left = 14
        Top = 141
        TabOrder = 4
        ExplicitLeft = 14
        ExplicitTop = 141
      end
      inherited btnCancelar: TBitBtn
        Left = 95
        Top = 141
        TabOrder = 5
        ExplicitLeft = 95
        ExplicitTop = 141
      end
      object edtNome: TEdit
        Left = 16
        Top = 72
        Width = 321
        Height = 23
        MaxLength = 100
        TabOrder = 1
      end
      object edtCidade: TEdit
        Left = 16
        Top = 112
        Width = 250
        Height = 23
        MaxLength = 50
        TabOrder = 2
      end
      object edtUF: TEdit
        Left = 280
        Top = 112
        Width = 57
        Height = 23
        CharCase = ecUpperCase
        MaxLength = 2
        TabOrder = 3
      end
    end
  end
  object DataSource: TDataSource
    DataSet = FDMemTable
    Left = 400
    Top = 200
  end
  object FDMemTable: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 400
    Top = 248
    object FDMemTableCodigo: TIntegerField
      FieldName = 'Codigo'
    end
    object FDMemTableNome: TStringField
      FieldName = 'Nome'
      Size = 100
    end
    object FDMemTableCidade: TStringField
      FieldName = 'Cidade'
      Size = 50
    end
    object FDMemTableUF: TStringField
      FieldName = 'UF'
      Size = 2
    end
  end
end
